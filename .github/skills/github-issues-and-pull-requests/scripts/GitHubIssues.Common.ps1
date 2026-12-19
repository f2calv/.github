#!/usr/bin/env pwsh
#Requires -Version 7.6

#region GitHub
function Invoke-IssueQuery {
    param([string]$Query, [hashtable]$Variables)
    $gh = Get-Command gh -CommandType Application -TotalCount 1
    $payload = @{ query = $Query; variables = $Variables } | ConvertTo-Json -Depth 12 -Compress
    $PSNativeCommandUseErrorActionPreference = $false
    $response = @($payload | & $gh.Source api graphql --hostname github.com --input - 2>$null)
    if ($LASTEXITCODE -ne 0) { throw 'GitHub request failed. Check gh authentication, permissions and rate limits.' }
    $result = ($response -join "`n") | ConvertFrom-Json -AsHashtable -DateKind String
    if ($result['errors'] -or !$result['data']) { throw 'Incomplete GitHub response. Check repository access.' }
    return $result.data
}

function Get-IssueRepository {
    param([string]$Repository, [string]$Fields, [hashtable]$Variables = @{}, [string]$Parameters = '')
    if ($Repository -notmatch '^[A-Za-z0-9-]+/[A-Za-z0-9_.-]+$') { throw 'Use owner/repository on GitHub.com.' }
    $Variables.owner, $Variables.name = $Repository.Split('/')
    $query = 'query($owner:String!,$name:String!' + $Parameters + ') {repository(owner:$owner,name:$name){' + $Fields + '}}'
    $repo = (Invoke-IssueQuery $query $Variables)['repository']
    if (!$repo) { throw "Cannot read $Repository. Check repository access." }
    return $repo
}

function Get-OpenIssue {
    param([string]$Repository, [int[]]$Numbers)
    $fields = 'id number state title body updatedAt issueType{name} milestone{number} parent{number} subIssues{totalCount} labels(first:100){nodes{name} pageInfo{hasNextPage}}'
    if ($Numbers) {
        if ($Numbers.Count -gt 50 -or ($Numbers | Where-Object { $_ -lt 1 } | Measure-Object).Count) {
            throw 'Select up to 50 positive issue numbers.'
        }
        $aliases = foreach ($n in $Numbers) { "i${n}:issue(number:$n){$fields}" }
        $repo = Get-IssueRepository $Repository ($aliases -join ' ')
        foreach ($n in $Numbers) {
            $issue = $repo["i$n"]
            if (!$issue -or $issue.state -ne 'OPEN') { throw "Expected open issue #$n in $Repository." }
            $issue
        }
        return
    }
    $cursor = $null
    do {
        $selection = 'issues(first:50,states:OPEN,orderBy:{field:CREATED_AT,direction:ASC},after:$cursor){pageInfo{endCursor hasNextPage} nodes{' + $fields + '}}'
        $page = (Get-IssueRepository $Repository $selection @{cursor=$cursor} ',$cursor:String').issues
        foreach ($issue in $page.nodes) { $issue }
        if ($page.pageInfo.hasNextPage -and (!$page.pageInfo.endCursor -or $cursor -ceq $page.pageInfo.endCursor)) {
            throw 'Invalid GitHub pagination cursor. Retry the audit.'
        }
        $cursor = $page.pageInfo.endCursor
    } while ($page.pageInfo.hasNextPage)
}
#endregion

#region Issue forms
function Get-IssueContract {
    param([string]$Repository, [hashtable]$Cache)
    $source = $Repository
    $query = 'visibility issueTypes(first:100){nodes{id name} pageInfo{hasNextPage}} object(expression:"HEAD:.github/ISSUE_TEMPLATE"){... on Tree{entries{name object{... on Blob{text}}}}}'
    if (!$Cache.ContainsKey($Repository)) { $Cache[$Repository] = Get-IssueRepository $Repository $query }
    $repo = $Cache[$Repository]
    if ($repo.issueTypes.pageInfo.hasNextPage) { throw 'Too many repository issue types to classify safely.' }
    $formsRepo = $repo
    if (!$repo.object) {
        $source = $Repository.Split('/')[0] + '/.github'
        if ($source -eq $Repository) { throw "No issue forms in $Repository." }
        if (!$Cache.ContainsKey($source)) { $Cache[$source] = Get-IssueRepository $source $query }
        $formsRepo = $Cache[$source]
        if ($formsRepo.visibility -ne 'PUBLIC' -or !$formsRepo.object) { throw "No public inherited forms at $source." }
    }
    if ($Cache.ContainsKey("forms:$source")) {
        return @{ source=$source; forms=$Cache["forms:$source"]; types=@($repo.issueTypes.nodes) }
    }
    $forms = [ordered]@{}
    $yq = Get-Command yq -CommandType Application -TotalCount 1
    $PSNativeCommandUseErrorActionPreference = $false
    $entries = @($formsRepo.object.entries | Where-Object { $_.name -match '\.ya?ml$' -and $_.name -notmatch '^config\.ya?ml$' })
    if (!$entries.Count) { throw "No YAML issue forms in $source. Local template directories suppress inheritance." }
    $texts = @($entries | ForEach-Object { $_.object.text })
    $json = @(ConvertTo-Json -InputObject $texts -Compress | & $yq.Source -p=json -o=json 'map(from_yaml)' - 2>$null)
    if ($LASTEXITCODE -ne 0) { throw "Cannot parse forms in $source. Check YAML and Mike Farah yq v4." }
    $documents = ($json -join "`n") | ConvertFrom-Json -AsHashtable -DateKind String -NoEnumerate
    if ($documents.Count -ne $entries.Count) { throw "Expected one YAML document per form in $source." }
    for ($i = 0; $i -lt $entries.Count; $i++) {
        $entry = $entries[$i]
        $form = $documents[$i]
        $prefix = [string]$form['title']
        $key = [IO.Path]::GetFileNameWithoutExtension($entry.name)
        if ($prefix -match '^\[([^]]+)\]:\s*$') { $key = $Matches[1] }
        $fields = @($form.body | Where-Object { $_.type -ne 'markdown' })
        $labels = @($fields | ForEach-Object { $_.attributes.label })
        if (!$fields.Count -or @($labels | Sort-Object -Unique).Count -ne $fields.Count -or $forms.Contains($key)) {
            throw "Ambiguous form or field labels in $($entry.name)."
        }
        $forms[$key] = @{ prefix=$prefix; type=$form['type']; fields=$fields; labels=$labels; defaults=$form['labels'] }
    }
    $Cache["forms:$source"] = $forms
    return @{ source=$source; forms=$forms; types=@($repo.issueTypes.nodes) }
}

function Read-IssueSections {
    param([string]$Body)
    $sections = [ordered]@{}
    $duplicates = @()
    $key = ''
    $fence = ''
    foreach ($line in ($Body -split '\r?\n')) {
        if ($fence) {
            if ($line -match "^ {0,3}$fence\s*$") { $fence = '' }
            elseif ($key -and $line.Trim()) { $sections[$key].Add('[code]') }
            continue
        }
        if ($line -match '^ {0,3}(`{3,}|~{3,})') {
            $marker = $Matches[1]
            $fence = "$($marker[0]){$($marker.Length),}"
        } elseif ($line -cmatch '^ {0,3}###\s+(.+?)\s*$') {
            $key = $Matches[1]
            if ($sections.Contains($key)) { $duplicates += $key }
            else { $sections[$key] = [Collections.Generic.List[string]]::new() }
        } elseif ($key) { $sections[$key].Add($line) }
    }
    return @{ sections=$sections; duplicates=$duplicates; unclosed=[bool]$fence }
}

function Test-IssueStructure {
    param([hashtable]$Issue, [hashtable]$Contract)
    $parsed = Read-IssueSections $Issue.body
    $sections = $parsed.sections
    $errors = [Collections.Generic.List[string]]::new()
    $review = [Collections.Generic.List[string]]::new()
    $type = $Issue.issueType?.name
    $forms = $Contract.forms
    $names = @($forms.Keys | Where-Object { $forms[$_].prefix -and $Issue.title.StartsWith($forms[$_].prefix, [StringComparison]::Ordinal) })
    $legacy = ($sections.Contains('What problem should this solve?') -and $sections.Contains('What outcome do you want?')) -or
        ($sections.Contains('What happened?') -and $sections.Contains('How can we reproduce it?'))
    if ($legacy) {
        $legacy = !@($forms.Values | Where-Object {
            'What problem should this solve?' -in $_.labels -or 'What happened?' -in $_.labels
        }).Count
    }
    $suggestion = $null
    if ($names.Count -eq 1) { $suggestion = $names[0] }
    if ($legacy -or !$suggestion) {
        $matchesByType = @($forms.Keys | Where-Object { $type -and $forms[$_].type -eq $type })
        if ($matchesByType.Count -eq 1) { $suggestion = $matchesByType[0] }
        elseif ($type -and $type -in $matchesByType) { $suggestion = $type }
        if ($Issue.subIssues.totalCount -and 'Epic' -in $matchesByType) { $suggestion = 'Epic' }
        elseif ('Spike' -in $forms.Keys -and $type -in 'Task','Feature' -and $Issue.title -match '\b(research|investigate|explore|compare)\b') { $suggestion = 'Spike' }
        if (!$suggestion) {
            $candidates = @($forms.Keys | Where-Object {
                $form = $forms[$_]
                @($form.labels | Where-Object { $sections.Contains($_) }).Count
            })
            if ($candidates.Count -eq 1) { $suggestion = $candidates[0] }
        }
    }
    if ($legacy) { $errors.Add('LEGACY') }
    if ($parsed.duplicates.Count) { $errors.Add('DUPLICATE') }
    if ($parsed.unclosed) { $errors.Add('UNCLOSED_FENCE') }
    if (!$suggestion -or $names.Count -gt 1) { $errors.Add('UNKNOWN_FORM') }
    else {
        $form = $forms[$suggestion]
        if (!$Issue.title.StartsWith($form.prefix, [StringComparison]::Ordinal) -or !$Issue.title.Substring($form.prefix.Length).Trim()) {
            $errors.Add('PREFIX')
        }
        if ($form.type -and $Contract.types.Count) {
            if ($form.type -notin @($Contract.types | ForEach-Object { $_.name })) { $review.Add('TYPE_UNAVAILABLE') }
            elseif ($type -ne $form.type) { $errors.Add('TYPE') }
        }
        elseif ($form.type) { $review.Add('TYPE_UNAVAILABLE') }
        $labels = @($Issue.labels.nodes | ForEach-Object { $_.name })
        if ($Issue.labels.pageInfo.hasNextPage) { $review.Add('LABELS_TRUNCATED') }
        elseif ($form.defaults) {
            foreach ($label in $form.defaults) { if ($label -notin $labels) { $review.Add('DEFAULT_LABEL') } }
        }
        if (!$legacy) {
            $previous = -1
            foreach ($key in $sections.Keys) {
                $position = [array]::IndexOf($form.labels, $key)
                if ($position -lt 0) { $errors.Add('UNKNOWN_SECTION') }
                elseif ($position -lt $previous) { $errors.Add('ORDER') }
                else { $previous = $position }
            }
            foreach ($field in $form.fields) {
                $label = $field.attributes.label
                $id = $field['id'] ?? [array]::IndexOf($form.labels, $label)
                $value = (($sections[$label] -join "`n") -replace '(?s)<!--.*?-->', '').Trim()
                $missing = !$value -or $value -match '^_?No response_?$'
                if ($missing -and $field['validations']?['required']) { $errors.Add("REQUIRED:$id") }
                elseif ($missing -and $id -in 'acceptance','verification','scope','questions','deliverables') { $review.Add("REVIEW:$id") }
                if ($field.type -eq 'checkboxes') {
                    foreach ($option in $field.attributes.options) {
                        if ($option['required'] -and $value -notmatch ('(?m)^\s*[-*] \[x\]\s+' + [regex]::Escape($option.label) + '\s*$')) {
                            $errors.Add("CHECK:$id")
                        }
                    }
                }
            }
        }
    }
    if (!$Issue.milestone -and $suggestion -notin 'Epic','Spike','Support') { $review.Add('NO_MILESTONE') }
    if (!$Issue.parent -and $suggestion -notin 'Epic','Support') { $review.Add('NO_PARENT') }
    return [ordered]@{
        number=$Issue.number; form=$suggestion; updatedAt=$Issue.updatedAt
        errors=@($errors | Select-Object -Unique); review=@($review | Select-Object -Unique)
    }
}
#endregion

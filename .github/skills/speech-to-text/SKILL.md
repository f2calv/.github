---
name: speech-to-text
description: 'Transcribe or translate authorized audio and video using an existing speech-to-text service. Use for Whisper ASR or whisper.cpp requests, audio preparation, timestamps, long recordings, transcript review and privacy-safe delivery. Model tuning belongs to ai-edge-inference; document extraction belongs to document-conversion.'
---

# Speech To Text

Produce a reviewable draft from a recording the user is authorized to process. This skill uses an
existing service; it does not install models, deploy workloads or assume a particular endpoint.
Read [Whisper service recipes](references/whisper-services.md) for audio preparation and the two
different HTTP contracts.

## Workflow

1. Establish the source and permission to process it, spoken language or auto-detection, whether the
   user wants a verbatim transcript or translation, target language, timestamps and output format.
   Ask when a choice materially affects the result. A transcript preserves the spoken language;
   Whisper's translation task produces English, not an arbitrary target language.
2. Discover the configured service and its installed version, supported API, authentication,
   model, language capabilities, size and timeout limits. Check access without sending a recording.
   Confirm the destination and permission before uploading audio, especially when another person
   or an external provider can access it. Do not copy private endpoints or credentials into files,
   logs or chat; use the approved local credential mechanism. Never disable TLS verification.
3. Check the media duration, streams and size locally. Use an accepted input directly, or prepare a
   temporary mono 16 kHz PCM WAV when the selected service requires it. Confirm available disk
   space and protect private intermediates. For long recordings, plan bounded requests using the
   service limits; preserve chunk offsets and any overlaps in timestamps. Do not assume a server
   accepts a large request or silently truncate the source.
4. Submit using the selected service's actual contract, with explicit task, language and output
   options where supported. Write to a new private draft, check transport and HTTP success and
   validate the returned format before accepting it. Surface errors, timeouts, partial results and
   unsupported options; do not report an empty or malformed response as a completed transcript.
5. Review the draft against the recording where feasible, particularly names, numbers, language
   switches, silence, chunk joins and translation. Speech models can invent words or omit speech.
   Mark uncertain passages rather than guessing; distinguish machine output from reviewed text.
   Preserve timestamps and do not invent speakers or imply diarization when it was not performed.
6. Deliver the requested file and summarize language, task, coverage, timestamp granularity and
   review limitations. Keep original media unchanged, protect drafts and intermediates from source
   control, and remove only temporary files created for the task when no longer needed.

Use [edge inference](../ai-edge-inference/SKILL.md) for model and hardware tuning, and
[document conversion](../document-conversion/SKILL.md) for document extraction or rendering.
Neither establishes permission to process a recording.

## Maintaining This Skill

- Recheck Whisper ASR and whisper.cpp request and response contracts, language and translation
  support, timestamp behavior, media conversion requirements, and authentication and upload limits
  when their versions or serving configuration change.
- Keep examples generic and use synthetic inputs when validating them; do not embed private
  endpoints, recordings or transcripts.

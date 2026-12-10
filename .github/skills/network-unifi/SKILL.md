---
name: network-unifi
description: 'Discover, design, change, benchmark and recover UniFi-managed networks safely. Use for WireGuard workstation onboarding, split-tunnel routing, private DNS and home.arpa TLS trust, VLANs, DHCP reservations, switch ports, multi-NIC Linux hosts, storage networks, post-outage NFS/Longhorn backup failures, routing asymmetry, MetalLB/ARP incidents and network performance validation.'
argument-hint: '[mode={audit|plan|apply|benchmark|recover}] [client-or-port] [network-purpose]'
compatibility: 'Requires an authenticated UniFi Network browser session for controller changes. Workstation VPN setup requires WireGuard and OS DNS/certificate tools; Linux network validation may require SSH, NetworkManager, iproute2, ethtool and iperf3.'
---

# UniFi Network Management

## Overview

Make UniFi and endpoint-network changes without losing management access, introducing Layer 2
ambiguity or measuring the wrong path. Separate controller state, switch-port state, endpoint state
and application behavior; each can look healthy while another layer is wrong.

Keep real networks, VLAN IDs, addresses, MACs, switch names, port numbers and household client data in
the owning private infrastructure repository. This skill carries only the reusable workflow.

Use [the storage-network reference](references/storage-network.md) for dual-NIC NAS, post-outage NFS
recovery and benchmark patterns.

Use [the workstation VPN reference](references/wireguard-workstation.md) to add a unique client to
an existing WireGuard server, preserve split routing, configure private DNS and install public CA
trust. Follow its onboarding sequence instead of the network-creation sequence below; identical
access does not mean copying another device's keys.

Use the [worked change-evidence record](./examples/change-evidence.md) to distinguish controller,
port, endpoint and application observations, compare measurements, and withhold acceptance when
one required client path fails. Its numbers are explicitly synthetic, not measured results.

## Safety Model

- `audit` and `plan` are read-only.
- `apply` changes the live network. Obtain explicit approval for the proposed network, subnet,
  switch port, reservation and endpoint behavior.
- Capture management access, default routes, application health and rollback values before a write.
- Make one control-plane change at a time and verify its effect before continuing.
- Let the user enter UniFi credentials in the shared browser. Never request, record or replay them.
- Never bridge two physical interfaces merely to provide fallback. A bridge can create a real Layer
  2 loop; two routed interfaces do not.
- Never place two ordinary host interfaces in the same subnet without a deliberately designed
  advanced-routing requirement. Expect ARP flux, asymmetric routing and service advertisement
  ambiguity.
- A DHCP reservation does not place a device in a VLAN. Port native-network or client VLAN
  configuration must also be correct.
- Do not treat switch Auto negotiation, endpoint carrier and actual negotiated speed as equivalent.
  Verify the endpoint with `ethtool`.

## Responsibility Boundary

| Layer | Authority |
| --- | --- |
| Networks, VLAN IDs, DHCP pools, reservations, switch ports | UniFi |
| Interface profile, default-route suppression, DNS behavior, policy routing | Endpoint configuration management |
| Service allow lists and listener behavior | Service configuration |
| Current topology, allocations, measurements and recovery notes | Private infrastructure documentation |

Do not encode controller-managed VLAN or reservation data as an unrelated host-static address. Do not
make endpoint configuration depend on a transient interface name without also guarding the hardware
MAC.

## Workflow

### 1. Establish The Existing State

Inventory networks, hidden VPN allocations, endpoint identity, routes, topology, application paths and baseline speed using the [discovery checklist](references/controller-and-endpoints.md#1-establish-the-existing-state). Never delete a dormant VPN just to reuse its range.

### 2. Identify The Endpoint Port Correctly

Use the client Connection field and cross-check the directly connected client; a MAC on an uplink is not the endpoint port. Follow [port identification and stale-record handling](references/controller-and-endpoints.md#2-identify-the-endpoint-port-correctly).

### 3. Design The Change

Preserve management, use distinct subnets and deliberate route/DNS ownership, and check all overlaps. Apply the [interface and network design rules](references/controller-and-endpoints.md#3-design-the-change).

### 4. Apply In Safe Order

Prepare the network, reservation and inactive profile before moving the verified port; activate, verify, then update services. Follow the [guarded sequence and reservation exception](references/controller-and-endpoints.md#4-apply-in-safe-order).

### 5. Configure Linux Endpoints

Bind profiles to interface and MAC; suppress secondary default routes/DNS and prove source-route symmetry. Use the [NetworkManager contract and commands](references/controller-and-endpoints.md#5-configure-linux-endpoints).

### 6. Protect MetalLB And Other L2 Services

A node-local 200 does not prove client ARP behavior. Follow the [layered L2 checks](references/controller-and-endpoints.md#6-protect-metallb-and-other-l2-services) and remove accidental same-subnet duplication before refreshing advertisements.

### 7. Validate Link Negotiation

Check both link partners, USB generation, negotiated speed and stability; do not force rejected driver settings. Use the [link checklist](references/controller-and-endpoints.md#7-validate-link-negotiation).

### 8. Benchmark Before And After

Measure both capacity and real workload on the intended path; one slow peer cannot prove a faster uplink. Follow the [benchmark isolation and cleanup requirements](references/benchmark-and-rollback.md#8-benchmark-before-and-after).

### 9. Verify And Roll Back

Require management, symmetric routing, approved clients, application health and idempotence evidence. Follow the [acceptance and rollback order](references/benchmark-and-rollback.md#9-verify-and-roll-back) before declaring success.

## Completion Report

Report:

- controller/network and endpoint changes;
- management and secondary addresses;
- default and policy-route results;
- negotiated link;
- before/after network and workload throughput;
- application checks;
- cleanup confirmation;
- remaining soak, firewall, DNS or failover work.

## Maintaining This Skill

- UniFi Network application behaviour and UI paths, which move between releases.
- WireGuard client routing/DNS behaviour, Windows trust stores and application-specific CA or
  encrypted-DNS handling; keep workstation onboarding and rollback aligned with those changes.
- Safety-model steps and benchmark commands proven or corrected during a change or recovery.
- Keep the evidence example's layer boundaries, measurement conditions and rollback gates aligned;
  static fixture validation never proves live connectivity or performance.

---
title: 'Demo – Self-deploying mode'
---

# Demo – Self-deploying mode

> **Draft:** Setup steps only, not run yet.

**Goal:** Show a userless deployment (kiosk or shared device) that authenticates with the TPM.

### Setup

1. Physical device with TPM 2.0 and TPM attestation, wired network.
2. Self-deploying deployment profile and device ESP assigned.
3. Expect `0x800705B4` on any VM, including Hyper-V vTPM (Learn: self-deploying mode requirements).
4. Before a second run: delete the device record in Intune.

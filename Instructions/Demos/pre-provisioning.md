---
title: 'Demo – Pre-provisioning'
---

# Demo – Pre-provisioning

> **Draft:** Setup steps only, not run yet.

**Goal:** Show the technician flow (Windows key five times in OOBE), the device ESP, reseal, and the user flow on a physical device.

### Setup

1. Physical device with TPM 2.0, registered for Autopilot, wired network.
2. Deployment profile with **Allow pre-provisioned deployment** set to Yes. VERIFY: setting name.
3. ESP assigned to the device; decide on *Only fail selected apps in technician phase*.
4. Before a second run: delete the device record in Intune (one-time pre-provisioning, Learn: known issues `0x80180014`).

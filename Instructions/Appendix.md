---
title: 'Appendix'
lab:
    title: 'Appendix'
    module: 'Appendix'
---

# Appendix

## Windows 11 Autopilot deployment process

<div class="apzoom" tabindex="0" aria-label="Windows 11 Autopilot deployment process – mouse wheel zooms, drag pans, double-click resets">
  <img src="Media/autopilot-flow-windows11.svg" alt="Windows 11 Autopilot deployment process" draggable="false">
  <div class="apzoom-bar">
    <button type="button" data-z="in" title="Zoom in">+</button>
    <button type="button" data-z="out" title="Zoom out">−</button>
    <button type="button" data-z="reset" title="Fit">Fit</button>
    <a href="Media/autopilot-flow-windows11.svg" target="_blank" rel="noopener" title="Open full size">↗</a>
  </div>
</div>

Mouse wheel zooms at the pointer, drag moves the chart, double-click fits it again. ↗ opens the chart full size in a new tab.

Redrawn for Windows 11 after the Microsoft Windows 10 Autopilot flowchart (2019). BitLocker and Autopilot Reset aren't shown.

## Recovery actions – where the paths split

<div class="apzoom" tabindex="0" aria-label="Recovery actions – mouse wheel zooms, drag pans, double-click resets">
  <img src="Media/windows-recovery-tree.svg" alt="Tree of Windows recovery actions: how Windows comes back, which option, where each path ends" draggable="false">
  <div class="apzoom-bar">
    <button type="button" data-z="in" title="Zoom in">+</button>
    <button type="button" data-z="out" title="Zoom out">−</button>
    <button type="button" data-z="reset" title="Fit">Fit</button>
    <a href="Media/windows-recovery-tree.svg" target="_blank" rel="noopener" title="Open full size">↗</a>
  </div>
</div>

From the problem on the left to the end state on the right: where point-in-time restore, Reinstall now, Fresh Start, Autopilot Reset, Wipe, Reset this PC and Cloud rebuild share a path and where they split (Lab 9.1).

<style>
  .apzoom { position: relative; overflow: hidden; border: 1px solid #d0d7de; border-radius: 6px; height: 75vh; min-height: 420px; background: #fff; cursor: grab; touch-action: none; user-select: none; }
  .apzoom.drag { cursor: grabbing; }
  .apzoom img { position: absolute; left: 0; top: 0; transform-origin: 0 0; max-width: none; }
  .apzoom-bar { position: absolute; right: 8px; top: 8px; display: flex; gap: 4px; }
  .apzoom-bar button, .apzoom-bar a { font: 600 14px/1 -apple-system, "Segoe UI", sans-serif; min-width: 30px; height: 30px; padding: 0 8px; border: 1px solid #d0d7de; border-radius: 6px; background: #f6f8fa; color: #24292f; cursor: pointer; display: inline-flex; align-items: center; justify-content: center; text-decoration: none; }
</style>
<script>
document.querySelectorAll('.apzoom').forEach(function (box) {
  var img = box.querySelector('img');
  var s = 1, x = 0, y = 0, fit = 1, drag = null;
  function apply() { img.style.transform = 'translate(' + x + 'px,' + y + 'px) scale(' + s + ')'; }
  function reset() {
    var w = img.naturalWidth || 1640, h = img.naturalHeight || 1265;
    fit = Math.min(box.clientWidth / w, box.clientHeight / h); s = fit;
    x = (box.clientWidth - w * s) / 2; y = (box.clientHeight - h * s) / 2; apply();
  }
  function zoomAt(f, cx, cy) {
    var ns = Math.min(Math.max(s * f, fit * 0.5), fit * 12);
    x = cx - (cx - x) * ns / s; y = cy - (cy - y) * ns / s; s = ns; apply();
  }
  box.addEventListener('wheel', function (e) {
    e.preventDefault();
    var r = box.getBoundingClientRect();
    zoomAt(e.deltaY < 0 ? 1.15 : 1 / 1.15, e.clientX - r.left, e.clientY - r.top);
  }, { passive: false });
  box.addEventListener('pointerdown', function (e) {
    if (e.target.closest('.apzoom-bar')) return;
    drag = { px: e.clientX, py: e.clientY, x: x, y: y }; box.setPointerCapture(e.pointerId); box.classList.add('drag');
  });
  box.addEventListener('pointermove', function (e) { if (!drag) return; x = drag.x + e.clientX - drag.px; y = drag.y + e.clientY - drag.py; apply(); });
  box.addEventListener('pointerup', function () { drag = null; box.classList.remove('drag'); });
  box.addEventListener('dblclick', reset);
  box.querySelector('.apzoom-bar').addEventListener('click', function (e) {
    var z = e.target.dataset && e.target.dataset.z; if (!z) return;
    if (z === 'reset') reset(); else zoomAt(z === 'in' ? 1.3 : 1 / 1.3, box.clientWidth / 2, box.clientHeight / 2);
  });
  if (img.complete) reset(); else img.addEventListener('load', reset);
  window.addEventListener('resize', reset);
});
</script>

## Links and sources

### Microsoft Learn

| Topic | Link |
|---|---|
| Windows Autopilot overview | <https://learn.microsoft.com/autopilot/overview> |
| What's new in Windows Autopilot | <https://learn.microsoft.com/autopilot/whats-new> |
| Windows Autopilot scenarios | <https://learn.microsoft.com/autopilot/tutorial/autopilot-scenarios> |
| Manually register devices | <https://learn.microsoft.com/autopilot/add-devices> |
| Pre-provisioned deployment | <https://learn.microsoft.com/autopilot/pre-provision> |
| Self-deploying mode | <https://learn.microsoft.com/autopilot/self-deploying> |
| Deployment for existing devices | <https://learn.microsoft.com/autopilot/existing-devices> |
| Known issues | <https://learn.microsoft.com/autopilot/known-issues> |
| Device preparation overview | <https://learn.microsoft.com/autopilot/device-preparation/overview> |
| Device preparation vs. Windows Autopilot | <https://learn.microsoft.com/autopilot/device-preparation/compare> |
| What's new in device preparation | <https://learn.microsoft.com/autopilot/device-preparation/whats-new> |
| Device association | <https://learn.microsoft.com/autopilot/device-preparation/device-association/overview> |
| Gather Autopilot information from ConfigMgr | <https://learn.microsoft.com/intune/configmgr/comanage/how-to-prepare-win10> |
| Windows Backup for Organizations | <https://learn.microsoft.com/intune/device-enrollment/windows/enable-backup-restore> |

### Community

| Topic | Link |
|---|---|
| AutopilotBranding (Michael Niehaus) | <https://github.com/mtniehaus/AutopilotBranding> |
| oofhours – Michael Niehaus' blog | <https://oofhours.com/> |
| Autopilot Companion Power App (Mike Meier) | <https://github.com/mmeierm/Autopilot-Companion> |

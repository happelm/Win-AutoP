# Third-party notices – Autopilot companion

## AutopilotQR

The device association part of `autopilot-companion.html` (parsing of the OOBE `devicelink` QR code, conversion to the `deviceLink` import format, Graph calls for `tenantAssociatedDevices`) is ported from [AutopilotQR](https://github.com/Simsen/AutopilotQR).

```text
MIT License

Copyright (c) 2026 Simon Eriksen

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Libraries loaded from jsDelivr at run time (not copied into this repo)

| Library | License |
|---|---|
| [@azure/msal-browser](https://github.com/AzureAD/microsoft-authentication-library-for-js) | MIT |
| [barcode-detector](https://github.com/Sec-ant/barcode-detector) (with zxing-wasm) | MIT |
| [qrcode-generator](https://github.com/kazuhikoarase/qrcode-generator) | MIT |

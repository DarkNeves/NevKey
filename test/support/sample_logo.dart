import 'dart:convert';
import 'dart:typed_data';

const sampleLogoBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAYAAADED76LAAAAEklEQVR4nGPQTT/6Hx9mGBkKAAMLlgH1n9MiAAAAAElFTkSuQmCC';

Uint8List sampleLogo() => base64Decode(sampleLogoBase64);

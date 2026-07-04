# Speaker Identification Research

I did a ton of research on May 30, 2025 into speaker identification. Here are some of my takeaways:
- Speaker identification on Flutter is hard while carrying flutter_wake_word library, which has a dependency version conflict on libonnxruntime.so with sherpa-onnx package, which purports to have easy speaker identification
- I tried using frill (terrible, shape incompatibilities) and frill-nofrontend (better shape, poor recognition), but it wasn't practical in the end. Recognition reliability was awful.
- I probably have to use tflite and compatible files to run models on Flutter, since the ONNX route is already occupied by flutter_wake_word
- I tried using SpeakerNet but couldn't get a conversion from ONNX to tflite working correctly with high fidelity on speaker recognition. 
- Eventually Claude and I just gave up and switched to an attempt to build a simpler speaker fingerprint from spectrum characteristics, but that's also proven unreliable, even with Claude's efforts at coding advanced vocal analysis techniques.... computer synthesized voices on macOS frequently reach the same similary values as my own voice does when I'm the owner
- I'd like to try ECAPA-TDNN, I hear good things, but I can't find a model that's immediately compatible with tflite. It seems like I'd have to run it on ONNX, and I have my doubts that onnxruntime-flutter package will work sympatico with flutter_wake_word

Next steps:
- If I have time to burn, try to get ECAPA-TDNN working with onxxruntime-flutter and test its compilation with flutter_wake_word

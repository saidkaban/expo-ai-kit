# expo-ai-kit consumer ProGuard/R8 rules (applied to apps that depend on this library).

# The optional text backend (llm config-plugin flag) is instantiated by
# reflection from ExpoAiKitModule, keep its constructor.
-keep class expo.modules.aikit.llm.AndroidLlmBackend {
    <init>(android.content.Context, expo.modules.aikit.LlmEventSink);
}

# The optional EmbeddingGemma backend (androidEmbeddings config-plugin flag) is
# instantiated by reflection from ExpoAiKitModule, keep its constructor.
-keep class expo.modules.aikit.embeddings.EmbeddingGemmaBackend {
    <init>(android.content.Context);
}

# The optional ML Kit speech backend (speech config-plugin flag) is
# instantiated by reflection from ExpoAiKitModule, keep its constructor.
-keep class expo.modules.aikit.speech.MlKitSpeechBackend {
    <init>(android.content.Context);
}

# The optional ML Kit vision backend (vision config-plugin option) is
# instantiated by reflection from ExpoAiKitModule, and it instantiates each
# compiled-in feature client the same way; keep their constructors.
-keep class expo.modules.aikit.vision.MlKitVisionBackend {
    <init>(android.content.Context);
}
-keep class expo.modules.aikit.vision.FaceDetectionClient {
    <init>(expo.modules.aikit.vision.VisionSupport);
}
-keep class expo.modules.aikit.vision.ImageLabelingClient {
    <init>(expo.modules.aikit.vision.VisionSupport);
}
-keep class expo.modules.aikit.vision.SubjectSegmentationClient {
    <init>(expo.modules.aikit.vision.VisionSupport);
}
-keep class expo.modules.aikit.vision.TextRecognitionClient {
    <init>(expo.modules.aikit.vision.VisionSupport);
}

# ML Kit discovers registrars by name from the merged manifest. R8 full
# mode can retain the class but still remove its no-argument constructor.
-if class expo.modules.aikit.vision.MlKitVisionBackend
-keep class com.google.mlkit.** implements com.google.firebase.components.ComponentRegistrar {
    <init>();
}

# LiteRT-LM ships no consumer rules; its JNI layer resolves Kotlin classes by
# name. These rules are inert when the classes are absent (llm disabled).
-keep class com.google.ai.edge.litertlm.** { *; }
-dontwarn com.google.ai.edge.litertlm.**

# MediaPipe tasks-text ships no consumer rules; its JNI layer resolves Java
# classes by name. These rules are inert when the classes are absent
# (embeddings disabled).
-keep class com.google.mediapipe.** { *; }
-dontwarn com.google.mediapipe.**

# MediaPipe's protobuf-lite runtime looks up generated fields by name.
# Apply these dependency rules only when the embedding backend is present.
-if class expo.modules.aikit.embeddings.EmbeddingGemmaBackend
-keepclassmembers class * extends com.google.protobuf.GeneratedMessageLite {
    <fields>;
}

# Flogger loads its platform by reflection and walks the stack to identify
# the logger's owner. Keep the two lookup frames from being inlined.
-if class expo.modules.aikit.embeddings.EmbeddingGemmaBackend
-keep class com.google.common.flogger.backend.** extends com.google.common.flogger.backend.Platform {
    public <init>();
}
-if class expo.modules.aikit.embeddings.EmbeddingGemmaBackend
-keepclasseswithmembers,allowshrinking public class com.google.common.flogger.* {
    public static com.google.common.flogger.* forEnclosingClass();
}
-if class expo.modules.aikit.embeddings.EmbeddingGemmaBackend
-keepclassmembers,allowobfuscation,allowshrinking public class com.google.common.flogger.backend.system.* {
    public !static java.lang.String findLoggingClass(java.lang.Class);
}

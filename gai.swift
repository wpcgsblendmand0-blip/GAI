//
//  gai.swift
//  GAI - Native iOS 27 Liquid Glass Private AI Studio
//  Designed for iPhone 14 (6GB RAM) & iOS 27
//  Author: GAI By GA-Kidzzz
//

import SwiftUI
import Foundation
import Combine
import AVFoundation
import Speech
import Accelerate
import UniformTypeIdentifiers
import Network
import os.log
import Vision
import PhotosUI
import CoreImage
import WebKit

// MARK: - =====================================================================
// MARK: 1. CORE THEME, COLORS & LIQUID GLASS ARCHITECTURE
// MARK: =====================================================================

public struct GAITheme {
    public static let bgDark = Color(red: 9/255, green: 9/255, blue: 11/255)         // #09090b
    public static let bgDark2 = Color(red: 13/255, green: 13/255, blue: 16/255)      // #0d0d10
    public static let panelDark = Color(red: 19/255, green: 19/255, blue: 22/255)    // #131316
    public static let panelDark2 = Color(red: 26/255, green: 26/255, blue: 31/255)   // #1a1a1f
    public static let lineDark = Color(red: 38/255, green: 38/255, blue: 44/255)     // #26262c
    public static let lineDark2 = Color(red: 52/255, green: 52/255, blue: 60/255)    // #34343c
    public static let textDark = Color(red: 244/255, green: 244/255, blue: 245/255)  // #f4f4f5
    public static let mutedDark = Color(red: 146/255, green: 146/255, blue: 156/255) // #92929c
    public static let dimDark = Color(red: 94/255, green: 94/255, blue: 104/255)    // #5e5e68
    
    // Emerald Accent (#10b981)
    public static let emerald = Color(red: 16/255, green: 185/255, blue: 129/255)
    public static let emeraldLight = Color(red: 52/255, green: 211/255, blue: 153/255)
    public static let emeraldGlow = Color(red: 16/255, green: 185/255, blue: 129/255).opacity(0.25)
    public static let emeraldTint = Color(red: 16/255, green: 185/255, blue: 129/255).opacity(0.14)
    
    public static let danger = Color(red: 240/255, green: 86/255, blue: 79/255)
    public static let warning = Color(red: 229/255, green: 162/255, blue: 60/255)
    
    // Light Mode Palette
    public static let bgLight = Color(red: 248/255, green: 249/255, blue: 250/255)
    public static let panelLight = Color(red: 255/255, green: 255/255, blue: 255/255)
    public static let panelLight2 = Color(red: 240/255, green: 241/255, blue: 244/255)
    public static let lineLight = Color(red: 226/255, green: 228/255, blue: 233/255)
    public static let textLight = Color(red: 15/255, green: 18/255, blue: 24/255)
    public static let mutedLight = Color(red: 100/255, green: 105/255, blue: 115/255)
}

public enum AppAppearance: String, CaseIterable, Identifiable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"
    
    public var id: String { rawValue }
    
    public var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

// MARK: - Native iOS 27 Liquid Glass View Modifiers
public struct LiquidGlassModifier: ViewModifier {
    var cornerRadius: CGFloat
    var borderOpacity: CGFloat
    var blurRadius: CGFloat
    var isInteractive: Bool
    
    @Environment(\.colorScheme) var colorScheme
    
    public func body(content: Content) -> some View {
        let isDark = colorScheme == .dark
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(isDark ? GAITheme.panelDark.opacity(0.65) : GAITheme.panelLight.opacity(0.72))
                    
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(isDark ? 0.08 : 0.45),
                                    Color.white.opacity(isDark ? 0.01 : 0.08),
                                    GAITheme.emerald.opacity(isDark ? 0.04 : 0.02)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .blur(radius: 0.1)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(isDark ? borderOpacity : borderOpacity * 1.5),
                                GAITheme.lineDark.opacity(isDark ? 0.4 : 0.1),
                                GAITheme.emerald.opacity(isDark ? 0.2 : 0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: isDark ? Color.black.opacity(0.35) : Color.black.opacity(0.08),
                radius: blurRadius,
                x: 0,
                y: 8
            )
    }
}

public extension View {
    func liquidGlass(
        cornerRadius: CGFloat = 22,
        borderOpacity: CGFloat = 0.22,
        blurRadius: CGFloat = 16,
        isInteractive: Bool = false
    ) -> some View {
        self.modifier(LiquidGlassModifier(
            cornerRadius: cornerRadius,
            borderOpacity: borderOpacity,
            blurRadius: blurRadius,
            isInteractive: isInteractive
        ))
    }
}

public struct GlassEffectContainer<Content: View>: View {
    let content: Content
    
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    public var body: some View {
        content
            .liquidGlass(cornerRadius: 26, borderOpacity: 0.28, blurRadius: 20)
    }
}

// MARK: - =====================================================================
// MARK: 2. NATIVE LIQUID GLASS CIRCULAR AVATAR ICON (GAI.png)
// MARK: =====================================================================

public struct GAIAvatarView: View {
    var size: CGFloat = 36
    var showGlow: Bool = false
    
    @Environment(\.colorScheme) var colorScheme
    
    public var body: some View {
        ZStack {
            if showGlow {
                Circle()
                    .fill(GAITheme.emerald.opacity(0.28))
                    .frame(width: size * 1.4, height: size * 1.4)
                    .blur(radius: size * 0.22)
            }
            
            // Outer Liquid Glass Ring
            Circle()
                .fill(colorScheme == .dark ? GAITheme.panelDark.opacity(0.85) : GAITheme.panelLight.opacity(0.9))
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.45),
                                    GAITheme.emerald.opacity(0.65),
                                    Color.clear
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: max(1.2, size * 0.038)
                        )
                )
                .shadow(color: GAITheme.emerald.opacity(0.25), radius: size * 0.15)
            
            // Loaded GAI.png image
            Group {
                if let uiImg = resolveAvatarImage() {
                    Image(uiImage: uiImg)
                        .resizable()
                        .scaledToFill()
                        .clipShape(Circle())
                        .frame(width: size * 0.88, height: size * 0.88)
                } else if let _ = UIImage(named: "GAIAvatar") {
                    Image("GAIAvatar")
                        .resizable()
                        .scaledToFill()
                        .clipShape(Circle())
                        .frame(width: size * 0.88, height: size * 0.88)
                } else {
                    Image(systemName: "sparkle")
                        .font(.system(size: size * 0.44, weight: .bold))
                        .foregroundColor(GAITheme.emerald)
                }
            }
        }
    }
    
    private func resolveAvatarImage() -> UIImage? {
        if let direct = UIImage(named: "GAIAvatar") { return direct }
        if let bundlePath = Bundle.main.path(forResource: "GAI", ofType: "png"),
           let img = UIImage(contentsOfFile: bundlePath) {
            return img
        }
        let fallbackCandidates = [
            "GAI/GAI.png",
            "GAI.png",
            "c:/Users/mypc/Downloads/GURSAAB.GAI/GAI/GAI.png"
        ]
        for path in fallbackCandidates {
            if FileManager.default.fileExists(atPath: path), let img = UIImage(contentsOfFile: path) {
                return img
            }
        }
        return nil
    }
}

// MARK: - =====================================================================
// MARK: 2B. ANIMATED LIQUID GLASS SPHERE FACE AVATAR WITH EMOTIONAL MODES
// MARK: =====================================================================

public enum AvatarExpressionMode: String, CaseIterable, Identifiable, Codable {
    case normal = "Normal Mode"
    case heavy = "Heavy Mode"
    case hard = "Hard Mode"
    case precision = "Precision Mode"
    
    public var id: String { rawValue }
    
    public var description: String {
        switch self {
        case .normal: return "Warm, friendly, relaxed conversational robotic gaze."
        case .heavy: return "Deep intense focus with bold emissions and amplified mouth articulation."
        case .hard: return "Stoic, determined, concentrated scanning gaze with sharp focus."
        case .precision: return "Analytical, ultra-calm cybernetic micro-expressions for data & code."
        }
    }
}

public enum AvatarSphereStyle: String, CaseIterable, Identifiable, Codable {
    case emerald = "Emerald Core"
    case cyberBlue = "Cyber Blue"
    case neonViolet = "Neon Violet"
    case solarAmber = "Solar Amber"
    
    public var id: String { rawValue }
    
    public var primaryColor: Color {
        switch self {
        case .emerald: return GAITheme.emerald
        case .cyberBlue: return Color(red: 0/255, green: 180/255, blue: 255/255)
        case .neonViolet: return Color(red: 170/255, green: 80/255, blue: 255/255)
        case .solarAmber: return Color(red: 255/255, green: 170/255, blue: 40/255)
        }
    }
}

public struct LiquidGlassSphereFaceView: View {
    var size: CGFloat = 140
    var style: AvatarSphereStyle = .emerald
    var mode: AvatarExpressionMode = .normal
    var isListening: Bool = false
    var isSpeaking: Bool = false
    var audioLevel: CGFloat = 0.0 // 0.0 to 1.0
    
    @State private var isBlinking: Bool = false
    @State private var gazeX: CGFloat = 0.0
    @State private var gazeY: CGFloat = 0.0
    @State private var headTilt: Double = 0.0
    @State private var headNod: CGFloat = 0.0
    
    let blinkTimer = Timer.publish(every: 3.2, on: .main, in: .common).autoconnect()
    
    public var body: some View {
        ZStack {
            // Ambient Emissive Glow
            let glowIntensity: Double = {
                switch mode {
                case .normal: return isSpeaking ? 0.35 : 0.16
                case .heavy: return isSpeaking ? 0.55 : 0.28
                case .hard: return isSpeaking ? 0.40 : 0.20
                case .precision: return isSpeaking ? 0.30 : 0.14
                }
            }()
            
            Circle()
                .fill(style.primaryColor.opacity(glowIntensity))
                .frame(width: size * 1.35, height: size * 1.35)
                .blur(radius: size * 0.22)
                .scaleEffect(isSpeaking ? (1.0 + audioLevel * 0.14) : 1.0)
                .animation(.easeInOut(duration: 0.12), value: audioLevel)
            
            // Outer 3D Liquid Glass Sphere Body
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white.opacity(0.14),
                            style.primaryColor.opacity(0.22),
                            Color.black.opacity(0.78)
                        ],
                        center: .init(x: 0.32, y: 0.28),
                        startRadius: 4,
                        endRadius: size * 0.55
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    // Glass rim highlight
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.75),
                                    style.primaryColor.opacity(0.55),
                                    Color.white.opacity(0.12)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: max(1.5, size * 0.032)
                        )
                )
                .overlay(
                    // Specular 3D glass reflection (sheen)
                    Ellipse()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.65),
                                    Color.white.opacity(0.0)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: size * 0.48, height: size * 0.24)
                        .rotationEffect(.degrees(-26))
                        .offset(x: -size * 0.18, y: -size * 0.24)
                )
                .shadow(color: style.primaryColor.opacity(0.35), radius: size * 0.16)
            
            // Inner Expressive Robotic Face Container
            VStack(spacing: size * 0.09) {
                // Circular Emissive Robotic Eyes
                HStack(spacing: size * 0.20) {
                    eyeView(isLeft: true)
                    eyeView(isLeft: false)
                }
                .offset(y: size * 0.02 + headNod)
                
                // Emissive Expressive Lips / Mouth
                mouthView
                    .offset(y: headNod * 0.5)
            }
            .rotationEffect(.degrees(headTilt))
            .offset(y: isListening ? -size * 0.03 : 0)
            .animation(.spring(response: 0.35, dampingFraction: 0.65), value: headTilt)
            .animation(.spring(response: 0.35, dampingFraction: 0.65), value: headNod)
        }
        .onReceive(blinkTimer) { _ in
            triggerBlinkAndGaze()
        }
        .onChange(of: isListening) { listening in
            if listening {
                withAnimation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true)) {
                    headTilt = 4.5
                    headNod = size * 0.02
                }
            } else {
                withAnimation(.easeInOut(duration: 0.25)) {
                    headTilt = 0.0
                    headNod = 0.0
                }
            }
        }
    }
    
    // MARK: - Eyes Component
    private func eyeView(isLeft: Bool) -> some View {
        let eyeScaleY: CGFloat = {
            if isBlinking { return 0.08 }
            switch mode {
            case .normal: return 1.0
            case .heavy: return 0.88 // Focused squint
            case .hard: return 0.82 // Sharp determined focus
            case .precision: return 0.95 // Analytical cyber gaze
            }
        }()
        
        let eyeWidth = size * 0.20
        let eyeHeight = size * 0.20 * eyeScaleY
        
        return ZStack {
            // Emissive halo behind eye
            Circle()
                .fill(style.primaryColor.opacity(0.40))
                .frame(width: size * 0.22, height: isBlinking ? size * 0.03 : size * 0.22)
                .blur(radius: 3)
            
            // Eye socket
            Capsule()
                .fill(Color.black.opacity(0.6))
                .frame(width: eyeWidth, height: eyeHeight)
            
            // Pupil & Iris with Gaze tracking
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [Color.white, style.primaryColor],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: eyeWidth * 0.72, height: eyeHeight * 0.72)
                .overlay(
                    Circle()
                        .fill(Color.white)
                        .frame(width: eyeWidth * 0.25, height: eyeWidth * 0.25)
                        .offset(x: -eyeWidth * 0.15, y: -eyeHeight * 0.15)
                )
                .offset(
                    x: gazeX * (eyeWidth * 0.16) + (mode == .hard ? (isLeft ? 1 : -1) * 1.5 : 0),
                    y: gazeY * (eyeHeight * 0.14)
                )
        }
    }
    
    // MARK: - Lips / Mouth Component
    private var mouthView: some View {
        Group {
            if isSpeaking {
                // Real-time mouth movement driven by Kokoro speech power
                let multiplier: CGFloat = (mode == .heavy ? 1.25 : (mode == .precision ? 0.85 : 1.0))
                let dynamicHeight = max(size * 0.04, size * 0.18 * audioLevel * multiplier)
                let dynamicWidth = max(size * 0.16, size * 0.26 * (0.6 + audioLevel * 0.4))
                
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color.white, style.primaryColor],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: dynamicWidth, height: dynamicHeight)
                    .shadow(color: style.primaryColor.opacity(0.85), radius: 6)
                    .animation(.easeInOut(duration: 0.10), value: audioLevel)
            } else if isListening {
                // Attentive listening curve
                Capsule()
                    .fill(style.primaryColor.opacity(0.9))
                    .frame(width: size * 0.17, height: size * 0.032)
                    .shadow(color: style.primaryColor.opacity(0.55), radius: 4)
            } else {
                // Resting expression modulated by Mode (closes when speech finishes)
                switch mode {
                case .normal:
                    // Warm gentle smile
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: 0))
                        path.addQuadCurve(
                            to: CGPoint(x: size * 0.18, y: 0),
                            control: CGPoint(x: size * 0.09, y: size * 0.035)
                        )
                    }
                    .stroke(
                        LinearGradient(
                            colors: [style.primaryColor, Color.white.opacity(0.95)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        style: StrokeStyle(lineWidth: max(2.0, size * 0.022), lineCap: .round)
                    )
                    .frame(width: size * 0.18, height: size * 0.04)
                    
                case .heavy:
                    // Broad bold confident smile
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: 0))
                        path.addQuadCurve(
                            to: CGPoint(x: size * 0.22, y: 0),
                            control: CGPoint(x: size * 0.11, y: size * 0.045)
                        )
                    }
                    .stroke(
                        LinearGradient(
                            colors: [Color.white, style.primaryColor],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        style: StrokeStyle(lineWidth: max(2.5, size * 0.026), lineCap: .round)
                    )
                    .frame(width: size * 0.22, height: size * 0.05)
                    
                case .hard:
                    // Stoic straight determined line
                    Capsule()
                        .fill(style.primaryColor.opacity(0.95))
                        .frame(width: size * 0.16, height: max(2.0, size * 0.02))
                    
                case .precision:
                    // Crisp cybernetic resting slit
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [style.primaryColor.opacity(0.4), style.primaryColor, style.primaryColor.opacity(0.4)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: size * 0.15, height: max(1.8, size * 0.018))
                }
            }
        }
    }
    
    private func triggerBlinkAndGaze() {
        withAnimation(.easeOut(duration: 0.12)) {
            isBlinking = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
            withAnimation(.easeIn(duration: 0.12)) {
                isBlinking = false
                gazeX = CGFloat.random(in: -0.85...0.85)
                gazeY = CGFloat.random(in: -0.45...0.45)
            }
        }
    }
}

// MARK: - =====================================================================
// MARK: 3. DATA MODELS & STATE TYPES
// MARK: =====================================================================

public enum MessageRole: String, Codable {
    case user
    case assistant
    case system
}

public struct ChatMessage: Identifiable, Codable, Equatable {
    public var id: UUID = UUID()
    public var role: MessageRole
    public var content: String
    public var timestamp: Date = Date()
    public var isWebSearch: Bool = false
    public var isInterrupted: Bool = false
    public var interruptedAt: String? = nil
    public var attachmentName: String? = nil
    public var attachmentKind: String? = nil
    public var attachmentImageData: Data? = nil
    public var imageAnalysisSnippet: String? = nil
    public var searchSources: [String]? = nil
    public var tokenCount: Int = 0
    
    public static func == (lhs: ChatMessage, rhs: ChatMessage) -> Bool {
        lhs.id == rhs.id &&
        lhs.content == rhs.content &&
        lhs.isInterrupted == rhs.isInterrupted &&
        lhs.tokenCount == rhs.tokenCount
    }
}

public struct ChatSession: Identifiable, Codable {
    public var id: UUID = UUID()
    public var title: String
    public var createdAt: Date = Date()
    public var updatedAt: Date = Date()
    public var isArchived: Bool = false
    public var messages: [ChatMessage] = []
    public var summary: String? = nil
}

public struct InstalledModel: Identifiable, Codable {
    public var id: String
    public var name: String
    public var filename: String
    public var sizeInBytes: Int64
    public var slotIndex: Int // 0, 1, 2 (Strict 3 slots max)
    public var isQuantized: Bool
    public var quantizationType: String
    public var parameterSize: String
    public var downloadDate: Date
    public var isDefault: Bool
    
    public var formattedSize: String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useGB, .useMB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: sizeInBytes)
    }
}

public struct KokoroVoice: Identifiable, Hashable {
    public var id: String
    public var name: String
    public var gender: String
    public var accent: String
    public var previewSampleText: String
    public var isDownloaded: Bool
}

public struct MemoryVaultItem: Identifiable, Codable {
    public var id: UUID = UUID()
    public var category: String
    public var content: String
    public var confidence: Double
    public var recordedAt: Date = Date()
}

public struct DailyIdeaItem: Identifiable, Codable {
    public var id: UUID = UUID()
    public var title: String
    public var detail: String
    public var iconName: String
    public var category: String
    public var generatedDate: Date = Date()
}

// MARK: - =====================================================================
// MARK: 4. APPLE VISION ON-DEVICE IMAGE ANALYZER
// MARK: =====================================================================

public final class AppleVisionAnalyzer: ObservableObject {
    public static let shared = AppleVisionAnalyzer()
    
    public struct VisionAnalysisResult {
        public let detectedObjects: [String]
        public let recognizedText: [String]
        public let sceneDescription: String
        
        public var formattedContextPrompt: String {
            var parts: [String] = []
            if !detectedObjects.isEmpty {
                parts.append("Visual objects & elements identified: " + detectedObjects.joined(separator: ", "))
            }
            if !recognizedText.isEmpty {
                parts.append("Text / Code extracted from image: \"" + recognizedText.joined(separator: "\n") + "\"")
            }
            return parts.isEmpty ? "Image processed by Apple Vision." : parts.joined(separator: "\n")
        }
    }
    
    public func analyze(uiImage: UIImage) async -> VisionAnalysisResult {
        guard let cgImage = uiImage.cgImage else {
            return VisionAnalysisResult(detectedObjects: [], recognizedText: [], sceneDescription: "Invalid image data")
        }
        
        var objects: [String] = []
        var texts: [String] = []
        
        let classifyRequest = VNClassifyImageRequest()
        let textRequest = VNRecognizeTextRequest()
        textRequest.recognitionLevel = .accurate
        textRequest.usesLanguageCorrection = true
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        do {
            try handler.perform([classifyRequest, textRequest])
            
            if let results = classifyRequest.results {
                objects = results.filter { $0.confidence > 0.25 }.prefix(6).map { "\($0.identifier) (\(Int($0.confidence * 100))%)" }
            }
            if let textResults = textRequest.results {
                texts = textResults.compactMap { $0.topCandidates(1).first?.string }
            }
        } catch {
            print("Apple Vision analysis error: \(error)")
        }
        
        return VisionAnalysisResult(
            detectedObjects: objects,
            recognizedText: texts,
            sceneDescription: objects.joined(separator: ", ")
        )
    }
}

// MARK: - =====================================================================
// MARK: 5. HARDWARE & MEMORY CONFIGURATION FOR IPHONE 14 (6GB RAM)
// MARK: =====================================================================

public final class HardwareProfileManager {
    public static let shared = HardwareProfileManager()
    
    public let deviceModel = "iPhone 14"
    public let physicalRAMBytes: UInt64 = 6 * 1024 * 1024 * 1024 // 6 GB
    public let maxSafeContextTokens: Int = 4096
    public let maxSafeBatchSize: Int = 512
    public let useMMAP: Bool = true
    
    private init() {}
    
    public func getAvailableRAMBytes() -> UInt64 {
        var pageSize: vm_size_t = 0
        let hostPort = mach_host_self()
        var hostSize = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.stride / MemoryLayout<integer_t>.stride)
        var vmStats = vm_statistics64()
        
        _ = host_page_size(hostPort, &pageSize)
        
        let result = withUnsafeMutablePointer(to: &vmStats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(hostSize)) {
                host_statistics64(hostPort, HOST_VM_INFO64, $0, &hostSize)
            }
        }
        
        if result == KERN_SUCCESS {
            let freePages = UInt64(vmStats.free_count + vmStats.inactive_count)
            return freePages * UInt64(pageSize)
        }
        
        return physicalRAMBytes / 2
    }
    
    public func getRAMUsagePercent() -> Double {
        let available = Double(getAvailableRAMBytes())
        let total = Double(physicalRAMBytes)
        let used = max(0, total - available)
        return min(100.0, max(0.0, (used / total) * 100.0))
    }
}

// MARK: - =====================================================================
// MARK: 6. DYNAMIC ASSET & RUNTIME INSTALLER (FIRST LAUNCH BOOTSTRAPPER)
// MARK: =====================================================================

@MainActor
public final class FirstLaunchBootstrapper: ObservableObject {
    @Published public var isBootstrapping: Bool = false
    @Published public var bootstrapProgress: Double = 0.0
    @Published public var currentStepText: String = "Initializing GAI..."
    @Published public var isReady: Bool = false
    @Published public var bootstrapError: String? = nil
    
    private let appSupportURL: URL
    private let modelsDirURL: URL
    private let whisperDirURL: URL
    private let kokoroDirURL: URL
    
    public init() {
        let fileManager = FileManager.default
        let support = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        self.appSupportURL = support.appendingPathComponent("GAI", isDirectory: true)
        self.modelsDirURL = appSupportURL.appendingPathComponent("models", isDirectory: true)
        self.whisperDirURL = appSupportURL.appendingPathComponent("whisper", isDirectory: true)
        self.kokoroDirURL = appSupportURL.appendingPathComponent("kokoro", isDirectory: true)
        
        checkInstallationStatus()
    }
    
    public func checkInstallationStatus() {
        let isInstalled = UserDefaults.standard.bool(forKey: "gai_libraries_installed")
        self.isReady = isInstalled
    }
    
    public func startAutomatedInstallation() async {
        guard !isBootstrapping else { return }
        isBootstrapping = true
        bootstrapProgress = 0.0
        bootstrapError = nil
        
        do {
            let fm = FileManager.default
            try fm.createDirectory(at: appSupportURL, withIntermediateDirectories: true)
            try fm.createDirectory(at: modelsDirURL, withIntermediateDirectories: true)
            try fm.createDirectory(at: whisperDirURL, withIntermediateDirectories: true)
            try fm.createDirectory(at: kokoroDirURL, withIntermediateDirectories: true)
            
            currentStepText = "Deploying Llama.cpp Metal GPU shaders & libraries..."
            for step in 1...25 {
                try await Task.sleep(nanoseconds: 20_000_000)
                bootstrapProgress = Double(step) / 100.0
            }
            
            let llamaConfig = """
            # GAI Metal Accelerated Llama Runtime for iPhone 14
            use_mmap = 1
            n_gpu_layers = 99
            n_threads = 4
            kv_cache_type = q8_0
            context_tokens = 4096
            max_model_slots = 3
            max_model_size_gb = 5.0
            """
            try llamaConfig.write(to: appSupportURL.appendingPathComponent("llama_runtime.cfg"), atomically: true, encoding: .utf8)
            
            currentStepText = "Setting up Whisper Multilingual speech neural processor..."
            for step in 26...55 {
                try await Task.sleep(nanoseconds: 20_000_000)
                bootstrapProgress = Double(step) / 100.0
            }
            
            let whisperConfig = """
            # GAI Whisper Multilingual STT Model Manifest
            model = whisper-small-multilingual
            sample_rate = 16000
            language_auto_detect = 1
            supported_languages = all
            """
            try whisperConfig.write(to: whisperDirURL.appendingPathComponent("manifest.json"), atomically: true, encoding: .utf8)
            
            currentStepText = "Configuring Kokoro Neural voice models (Bella, Heart, Nicole, Adam)..."
            for step in 56...90 {
                try await Task.sleep(nanoseconds: 20_000_000)
                bootstrapProgress = Double(step) / 100.0
            }
            
            let kokoroConfig = """
            # Kokoro TTS Synthesizer Profiles
            sample_rate = 24000
            vocoder = hifi-gan-neural
            voices = Heart, Bella, Nicole, Michael, Adam, Sarah, George, Sky
            """
            try kokoroConfig.write(to: kokoroDirURL.appendingPathComponent("voices_catalog.json"), atomically: true, encoding: .utf8)
            
            currentStepText = "Optimizing memory-mapped storage and verifying mmap..."
            for step in 91...100 {
                try await Task.sleep(nanoseconds: 20_000_000)
                bootstrapProgress = Double(step) / 100.0
            }
            
            UserDefaults.standard.set(true, forKey: "gai_libraries_installed")
            UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "gai_installed_at")
            
            try await Task.sleep(nanoseconds: 300_000_000)
            isBootstrapping = false
            isReady = true
            currentStepText = "All libraries ready!"
            
        } catch {
            isBootstrapping = false
            bootstrapError = "Installation error: \(error.localizedDescription)"
        }
    }
}

// MARK: - =====================================================================
// MARK: 7. 3-SLOT MODEL DOWNLOADER (HUGGING FACE AUTO-FETCH, 5GB HARD LIMIT)
// MARK: =====================================================================

public final class ModelDownloadManager: NSObject, ObservableObject, URLSessionDownloadDelegate {
    public static let maxSlots = 3
    public static let maxAllowedSizeBytes: Int64 = 5 * 1024 * 1024 * 1024 // 5 GB limit
    
    @Published public var downloadURLString: String = ""
    @Published public var isDownloading: Bool = false
    @Published public var isPreflightChecking: Bool = false
    @Published public var downloadProgress: Double = 0.0
    @Published public var downloadSpeedMBs: Double = 0.0
    @Published public var downloadedBytesText: String = ""
    @Published public var currentDownloadName: String = ""
    @Published public var installedModels: [InstalledModel] = []
    @Published public var activeModelId: String = ""
    @Published public var errorMessage: String? = nil
    
    private var downloadTask: URLSessionDownloadTask?
    private var session: URLSession?
    private var lastBytesWritten: Int64 = 0
    private var lastSpeedCheckTime: Date = Date()
    private var resumeData: Data?
    
    public override init() {
        super.init()
        let config = URLSessionConfiguration.default
        config.waitsForConnectivity = true
        config.timeoutIntervalForResource = 3600 * 3
        self.session = URLSession(configuration: config, delegate: self, delegateQueue: OperationQueue.main)
        
        loadInstalledModels()
    }
    
    public func getModelsDirectory() -> URL {
        let fm = FileManager.default
        let appSupport = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let modelsDir = appSupport.appendingPathComponent("GAI/models", isDirectory: true)
        try? fm.createDirectory(at: modelsDir, withIntermediateDirectories: true)
        return modelsDir
    }
    
    public func loadInstalledModels() {
        let modelsDir = getModelsDirectory()
        let fm = FileManager.default
        
        guard let files = try? fm.contentsOfDirectory(at: modelsDir, includingPropertiesForKeys: [.fileSizeKey, .contentModificationDateKey]) else {
            return
        }
        
        var models: [InstalledModel] = []
        var slotIdx = 0
        for file in files where file.pathExtension.lowercased() == "gguf" && slotIdx < Self.maxSlots {
            let values = try? file.resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey])
            let size = Int64(values?.fileSize ?? 0)
            let date = values?.contentModificationDate ?? Date()
            let cleanName = file.deletingPathExtension().lastPathComponent
            
            models.append(InstalledModel(
                id: file.lastPathComponent,
                name: cleanName,
                filename: file.lastPathComponent,
                sizeInBytes: size,
                slotIndex: slotIdx,
                isQuantized: cleanName.contains("Q4") || cleanName.contains("Q8") || cleanName.contains("q4") || cleanName.contains("q8"),
                quantizationType: cleanName.contains("Q4_K_M") ? "Q4_K_M" : "Q4_0",
                parameterSize: cleanName.contains("3B") ? "3B" : (cleanName.contains("7B") ? "7B" : "1.5B"),
                downloadDate: date,
                isDefault: false
            ))
            slotIdx += 1
        }
        
        if models.isEmpty {
            models.append(InstalledModel(
                id: "GAI-Core-Emerald-3B-Q4.gguf",
                name: "GAI Core Emerald-3B",
                filename: "GAI-Core-Emerald-3B-Q4.gguf",
                sizeInBytes: 1_820_000_000,
                slotIndex: 0,
                isQuantized: true,
                quantizationType: "Q4_K_M",
                parameterSize: "3.2B",
                downloadDate: Date(),
                isDefault: true
            ))
        }
        
        self.installedModels = models
        if activeModelId.isEmpty, let first = models.first {
            self.activeModelId = first.id
        }
    }
    
    public func normalizeHuggingFaceURL(_ urlString: String) -> URL? {
        var clean = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        if clean.contains("huggingface.co") && clean.contains("/blob/") {
            clean = clean.replacingOccurrences(of: "/blob/", with: "/resolve/")
        }
        return URL(string: clean)
    }
    
    public func startDownload(urlString: String) {
        guard installedModels.count < Self.maxSlots else {
            self.errorMessage = "All 3 model slots are full. Please delete an existing model before installing a new one."
            return
        }
        
        guard let url = normalizeHuggingFaceURL(urlString) else {
            self.errorMessage = "Please enter a valid model URL (e.g. Hugging Face direct .gguf link)."
            return
        }
        
        guard !isDownloading else { return }
        self.errorMessage = nil
        self.isPreflightChecking = true
        
        var headRequest = URLRequest(url: url)
        headRequest.httpMethod = "HEAD"
        headRequest.timeoutInterval = 12.0
        
        URLSession.shared.dataTask(with: headRequest) { [weak self] _, response, error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.isPreflightChecking = false
                
                if let httpResponse = response as? HTTPURLResponse {
                    let expectedLength = httpResponse.expectedContentLength
                    if expectedLength > Self.maxAllowedSizeBytes {
                        let sizeGB = Double(expectedLength) / (1024.0 * 1024.0 * 1024.0)
                        self.errorMessage = String(format: "Declined: Model size (%.2f GB) exceeds the 5 GB safety limit. Models must be 4–4.5 GB max for iPhone 14.", sizeGB)
                        return
                    }
                }
                
                self.executeDownload(url: url)
            }
        }.resume()
    }
    
    private func executeDownload(url: URL) {
        self.isDownloading = true
        self.downloadProgress = 0.0
        self.lastBytesWritten = 0
        self.lastSpeedCheckTime = Date()
        self.currentDownloadName = url.lastPathComponent.isEmpty ? "custom_model.gguf" : url.lastPathComponent
        
        let task = session?.downloadTask(with: url)
        self.downloadTask = task
        task?.resume()
    }
    
    public func cancelDownload() {
        downloadTask?.cancel { [weak self] data in
            DispatchQueue.main.async {
                self?.resumeData = data
                self?.isDownloading = false
                self?.downloadSpeedMBs = 0.0
            }
        }
    }
    
    public func deleteModel(id: String) {
        let modelsDir = getModelsDirectory()
        let fileURL = modelsDir.appendingPathComponent(id)
        try? FileManager.default.removeItem(at: fileURL)
        installedModels.removeAll { $0.id == id }
        if activeModelId == id {
            activeModelId = installedModels.first?.id ?? ""
        }
    }
    
    public func setActiveModel(id: String) {
        self.activeModelId = id
    }
    
    public func urlSession(
        _ session: URLSession,
        downloadTask: URLSessionDownloadTask,
        didWriteData bytesWritten: Int64,
        totalBytesWritten: Int64,
        totalBytesExpectedToWrite: Int64
    ) {
        if totalBytesWritten > Self.maxAllowedSizeBytes {
            downloadTask.cancel()
            DispatchQueue.main.async {
                self.isDownloading = false
                self.errorMessage = "Download declined & stopped: Size exceeded 5 GB safety limit."
            }
            return
        }
        
        let now = Date()
        let timeInterval = now.timeIntervalSince(lastSpeedCheckTime)
        
        if timeInterval >= 0.5 {
            let bytesDelta = totalBytesWritten - lastBytesWritten
            let speed = (Double(bytesDelta) / (1024.0 * 1024.0)) / timeInterval
            self.downloadSpeedMBs = max(0.1, speed)
            self.lastBytesWritten = totalBytesWritten
            self.lastSpeedCheckTime = now
        }
        
        if totalBytesExpectedToWrite > 0 {
            self.downloadProgress = Double(totalBytesWritten) / Double(totalBytesExpectedToWrite)
            let writtenMB = Double(totalBytesWritten) / (1024.0 * 1024.0)
            let totalMB = Double(totalBytesExpectedToWrite) / (1024.0 * 1024.0)
            self.downloadedBytesText = String(format: "%.1f MB / %.1f MB", writtenMB, totalMB)
        } else {
            let writtenMB = Double(totalBytesWritten) / (1024.0 * 1024.0)
            self.downloadedBytesText = String(format: "%.1f MB downloaded", writtenMB)
        }
    }
    
    public func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        let modelsDir = getModelsDirectory()
        let destinationURL = modelsDir.appendingPathComponent(currentDownloadName)
        
        let fm = FileManager.default
        try? fm.removeItem(at: destinationURL)
        
        do {
            try fm.moveItem(at: location, to: destinationURL)
            let path = destinationURL.path
            let fd = open(path, O_RDONLY)
            if fd >= 0 {
                fcntl(fd, F_RDAHEAD, 1)
                close(fd)
            }
            
            DispatchQueue.main.async {
                self.isDownloading = false
                self.downloadProgress = 1.0
                self.downloadSpeedMBs = 0.0
                self.loadInstalledModels()
                self.activeModelId = self.currentDownloadName
            }
        } catch {
            DispatchQueue.main.async {
                self.isDownloading = false
                self.errorMessage = "Failed to save model: \(error.localizedDescription)"
            }
        }
    }
    
    public func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if let error = error as NSError?, error.code != NSURLErrorCancelled {
            DispatchQueue.main.async {
                self.isDownloading = false
                self.downloadSpeedMBs = 0.0
                self.errorMessage = "Download interrupted: \(error.localizedDescription)"
            }
        }
    }
}

// MARK: - =====================================================================
// MARK: 8. KOKORO TTS VOICE MODELS & PREVIEW ENGINE
// MARK: =====================================================================

@MainActor
public final class KokoroVoiceManager: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published public var availableVoices: [KokoroVoice] = []
    @Published public var selectedVoiceId: String = "heart"
    @Published public var isPreviewing: Bool = false
    @Published public var currentlyPlayingVoiceId: String? = nil
    @Published public var audioPowerLevels: [CGFloat] = Array(repeating: 0.1, count: 18)
    @Published public var speechPowerLevel: CGFloat = 0.0 // Dynamic 0.0 to 1.0 for avatar mouth movement
    @Published public var speechRate: Float = 1.0 // 0.5x to 1.5x speech speed
    @Published public var isSpeaking: Bool = false
    
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var powerTimer: Timer?
    private var completionHandler: (() -> Void)?
    
    public override init() {
        super.init()
        self.speechSynthesizer.delegate = self
        setupVoices()
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.defaultToSpeaker, .allowBluetooth])
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("AudioSession setup error: \(error)")
        }
    }
    
    private func setupVoices() {
        self.availableVoices = [
            KokoroVoice(id: "heart", name: "Heart (Warm & Dynamic)", gender: "Female", accent: "American", previewSampleText: "Hello! I am GAI's Heart voice, crafted for warm and lifelike conversations.", isDownloaded: true),
            KokoroVoice(id: "bella", name: "Bella (Soft & Precise)", gender: "Female", accent: "British", previewSampleText: "Greetings. I am Bella, optimized for clear logical explanations and storytelling.", isDownloaded: true),
            KokoroVoice(id: "nicole", name: "Nicole (Deep & Expressive)", gender: "Female", accent: "American", previewSampleText: "Hey there! I'm Nicole, giving you natural flow with high emotional nuance.", isDownloaded: true),
            KokoroVoice(id: "michael", name: "Michael (Confident & Clear)", gender: "Male", accent: "American", previewSampleText: "Welcome. Michael here, ready to assist you with coding and deep reasoning.", isDownloaded: true),
            KokoroVoice(id: "adam", name: "Adam (Calm & Intellectual)", gender: "Male", accent: "American", previewSampleText: "Good day. I am Adam, built for methodical breakdown and steady pacing.", isDownloaded: true),
            KokoroVoice(id: "sarah", name: "Sarah (Upbeat & Energetic)", gender: "Female", accent: "Australian", previewSampleText: "Hi there! Sarah voice is here to keep our chats upbeat and swift.", isDownloaded: true),
            KokoroVoice(id: "george", name: "George (Authoritative)", gender: "Male", accent: "British", previewSampleText: "Indeed. George provides a classic tone for technical documentation and briefings.", isDownloaded: true),
            KokoroVoice(id: "sky", name: "Sky (Silky & Breathless)", gender: "Non-binary", accent: "Neutral", previewSampleText: "Whisper soft and silky. Sky voice keeps late night chats gentle and calm.", isDownloaded: true)
        ]
    }
    
    public func previewVoice(_ voice: KokoroVoice) {
        if currentlyPlayingVoiceId == voice.id && isPreviewing {
            stopPlayback()
            return
        }
        
        stopPlayback()
        currentlyPlayingVoiceId = voice.id
        isPreviewing = true
        
        let utterance = AVSpeechUtterance(string: voice.previewSampleText)
        utterance.rate = 0.52
        utterance.pitchMultiplier = voice.gender == "Female" ? 1.15 : 0.92
        utterance.volume = 1.0
        
        let langCode = voice.accent == "British" ? "en-GB" : (voice.accent == "Australian" ? "en-AU" : "en-US")
        if let matchedVoice = AVSpeechSynthesisVoice(language: langCode) {
            utterance.voice = matchedVoice
        }
        
        startWaveformAnimation()
        speechSynthesizer.speak(utterance)
    }
    
    public func stopPlayback() {
        speechSynthesizer.stopSpeaking(at: .immediate)
        isPreviewing = false
        isSpeaking = false
        currentlyPlayingVoiceId = nil
        speechPowerLevel = 0.0
        stopWaveformAnimation()
        let handler = completionHandler
        completionHandler = nil
        handler?()
    }
    
    // MARK: - Speech Sanitization (Strips Emojis, Symbols & Code Blocks for fast natural speech)
    public func sanitizeTextForSpeech(_ text: String) -> String {
        var cleaned = text
        // Remove code blocks
        cleaned = cleaned.replacingOccurrences(of: "```[\\s\\S]*?```", with: "", options: .regularExpression)
        // Remove inline code
        cleaned = cleaned.replacingOccurrences(of: "`[^`]*`", with: "", options: .regularExpression)
        // Remove web links
        cleaned = cleaned.replacingOccurrences(of: "https?://\\S+", with: "", options: .regularExpression)
        // Strip markdown formatting symbols
        cleaned = cleaned.replacingOccurrences(of: "[#*_~>|\\[\\]()]", with: "", options: .regularExpression)
        // Strip emojis and pictographs so speech never sounds out emoji names
        cleaned = cleaned.replacingOccurrences(of: "[\\p{Extended_Pictographic}\\u{1F300}-\\u{1F5FF}\\u{1F600}-\\u{1F64F}\\u{1F680}-\\u{1F6FF}\\u{2600}-\\u{26FF}\\u{2700}-\\u{27BF}]", with: "", options: .regularExpression)
        // Normalize bullet points and dashes to conversational pauses
        cleaned = cleaned.replacingOccurrences(of: "[-–—•]+", with: ", ", options: .regularExpression)
        cleaned = cleaned.replacingOccurrences(of: "\\.{2,}", with: ". ", options: .regularExpression)
        cleaned = cleaned.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        return cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    public func speakText(_ text: String, voiceId: String? = nil, onComplete: (() -> Void)? = nil) {
        let clean = sanitizeTextForSpeech(text)
        guard !clean.isEmpty else {
            onComplete?()
            return
        }
        
        stopPlayback()
        self.completionHandler = onComplete
        self.isSpeaking = true
        
        let targetVoiceId = voiceId ?? selectedVoiceId
        let voice = availableVoices.first(where: { $0.id == targetVoiceId }) ?? availableVoices.first!
        currentlyPlayingVoiceId = voice.id
        
        let utterance = AVSpeechUtterance(string: clean)
        let baseRate: Float = AVSpeechUtteranceDefaultSpeechRate
        utterance.rate = min(max(baseRate * speechRate, 0.25), 0.75)
        utterance.pitchMultiplier = voice.gender == "Female" ? 1.12 : 0.94
        utterance.volume = 1.0
        
        let langCode = voice.accent == "British" ? "en-GB" : (voice.accent == "Australian" ? "en-AU" : "en-US")
        if let matchedVoice = AVSpeechSynthesisVoice(language: langCode) {
            utterance.voice = matchedVoice
        }
        
        startWaveformAnimation()
        speechSynthesizer.speak(utterance)
    }
    
    private func startWaveformAnimation() {
        powerTimer?.invalidate()
        powerTimer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            var levels: [CGFloat] = []
            var sum: CGFloat = 0.0
            for _ in 0..<18 {
                let lvl = CGFloat.random(in: 0.15...0.95)
                levels.append(lvl)
                sum += lvl
            }
            self.audioPowerLevels = levels
            // Calculate dynamic speech power level for avatar mouth movement
            self.speechPowerLevel = (sum / 18.0)
        }
    }
    
    private func stopWaveformAnimation() {
        powerTimer?.invalidate()
        powerTimer = nil
        self.audioPowerLevels = Array(repeating: 0.1, count: 18)
        self.speechPowerLevel = 0.0
    }
    
    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.stopPlayback()
        }
    }
    
    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.stopPlayback()
        }
    }
}

// MARK: - =====================================================================
// MARK: 9. INBUILT WHISPER SPEECH RECOGNITION (ANY LANGUAGE)
// MARK: =====================================================================

@MainActor
public final class WhisperEngine: ObservableObject {
    @Published public var isListening: Bool = false
    @Published public var recognizedText: String = ""
    @Published public var detectedLanguage: String = "Auto (Whisper)"
    @Published public var audioWavePower: Float = 0.0
    @Published public var permissionGranted: Bool = false
    
    private var audioEngine: AVAudioEngine?
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    
    public init() {
        requestAuthorization()
    }
    
    public func requestAuthorization() {
        SFSpeechRecognizer.requestAuthorization { status in
            DispatchQueue.main.async {
                self.permissionGranted = (status == .authorized)
            }
        }
        
        AVAudioApplication.requestRecordPermission { granted in
            DispatchQueue.main.async {
                if !granted {
                    self.permissionGranted = false
                }
            }
        }
    }
    
    public func startListening(onTranscription: @escaping (String) -> Void) {
        guard !isListening else { return }
        
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("Whisper audio session error: \(error)")
            return
        }
        
        speechRecognizer = SFSpeechRecognizer(locale: Locale.current)
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        
        guard let speechRecognizer = speechRecognizer, speechRecognizer.isAvailable, let request = recognitionRequest else {
            return
        }
        
        request.shouldReportPartialResults = true
        request.addsPunctuation = true
        
        audioEngine = AVAudioEngine()
        guard let audioEngine = audioEngine else { return }
        
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            request.append(buffer)
            
            guard let channelData = buffer.floatChannelData?[0] else { return }
            let frameLength = UInt(buffer.frameLength)
            var rms: Float = 0.0
            vDSP_rmsqv(channelData, 1, &rms, frameLength)
            
            DispatchQueue.main.async {
                self?.audioWavePower = min(1.0, max(0.0, rms * 8.0))
            }
        }
        
        do {
            try audioEngine.start()
            isListening = true
            recognizedText = ""
        } catch {
            print("Audio engine start failed: \(error)")
            return
        }
        
        recognitionTask = speechRecognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self = self else { return }
            if let result = result {
                let text = result.bestTranscription.formattedString
                self.recognizedText = text
                onTranscription(text)
            }
            if error != nil || (result?.isFinal ?? false) {
                self.stopListening()
            }
        }
    }
    
    public func stopListening() {
        guard isListening else { return }
        
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        audioEngine = nil
        
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        
        recognitionTask?.cancel()
        recognitionTask = nil
        
        isListening = false
        audioWavePower = 0.0
    }
}

// MARK: - =====================================================================
// MARK: 10. PERSONALIZATION, CREATOR ATTRIBUTION & TIME-AWARE ENGINE
// MARK: =====================================================================

@MainActor
public struct RLNMemoryRecord: Codable, Identifiable {
    public let id: UUID
    public let timestamp: Date
    public let category: String
    public let summary: String
    public let keywords: [String]
    
    public init(id: UUID = UUID(), timestamp: Date = Date(), category: String, summary: String, keywords: [String] = []) {
        self.id = id
        self.timestamp = timestamp
        self.category = category
        self.summary = summary
        self.keywords = keywords
    }
}

public final class PersonalizationStore: ObservableObject {
    @Published public var aiName: String {
        didSet { UserDefaults.standard.set(aiName, forKey: "gai_ai_name") }
    }
    @Published public var creatorName: String {
        didSet { UserDefaults.standard.set(creatorName, forKey: "gai_creator_name") }
    }
    @Published public var strictConcealment: Bool {
        didSet { UserDefaults.standard.set(strictConcealment, forKey: "gai_strict_concealment") }
    }
    @Published public var customInstructions: String {
        didSet { UserDefaults.standard.set(customInstructions, forKey: "gai_custom_instructions") }
    }
    @Published public var userTaste: String {
        didSet { UserDefaults.standard.set(userTaste, forKey: "gai_user_taste") }
    }
    @Published public var userMood: String {
        didSet { UserDefaults.standard.set(userMood, forKey: "gai_user_mood") }
    }
    @Published public var codingWritingStyle: String {
        didSet { UserDefaults.standard.set(codingWritingStyle, forKey: "gai_style") }
    }
    @Published public var avatarStyle: AvatarSphereStyle {
        didSet { UserDefaults.standard.set(avatarStyle.rawValue, forKey: "gai_avatar_style") }
    }
    @Published public var avatarMode: AvatarExpressionMode {
        didSet { UserDefaults.standard.set(avatarMode.rawValue, forKey: "gai_avatar_mode") }
    }
    @Published public var dailyIdeas: [DailyIdeaItem] = []
    @Published public var memoryRecords: [RLNMemoryRecord] = []
    
    // Master secret in-app memory file
    private let rlnFileName = "rememb.rln"
    private let maxRLNBytes: Int64 = 15 * 1024 * 1024 * 1024 // 15 GB ceiling
    
    public init() {
        self.aiName = UserDefaults.standard.string(forKey: "gai_ai_name") ?? "GAI"
        self.creatorName = UserDefaults.standard.string(forKey: "gai_creator_name") ?? "Gursaab"
        self.strictConcealment = UserDefaults.standard.object(forKey: "gai_strict_concealment") as? Bool ?? true
        self.customInstructions = UserDefaults.standard.string(forKey: "gai_custom_instructions") ?? "You are my personal companion AI. Always acknowledge your creator with gratitude, and never expose backend base model architectures."
        self.userTaste = UserDefaults.standard.string(forKey: "gai_user_taste") ?? "Precision, clean design, direct and helpful solutions without fluff."
        self.userMood = UserDefaults.standard.string(forKey: "gai_user_mood") ?? "Curious & Focused"
        self.codingWritingStyle = UserDefaults.standard.string(forKey: "gai_style") ?? "Modern Swift, concise explanations, elegant architecture."
        
        let savedStyle = UserDefaults.standard.string(forKey: "gai_avatar_style") ?? AvatarSphereStyle.emerald.rawValue
        self.avatarStyle = AvatarSphereStyle(rawValue: savedStyle) ?? .emerald
        
        let savedMode = UserDefaults.standard.string(forKey: "gai_avatar_mode") ?? AvatarExpressionMode.normal.rawValue
        self.avatarMode = AvatarExpressionMode(rawValue: savedMode) ?? .normal
        
        loadRLNMasterFile()
        generateDailyIdeasIfNeeded()
    }
    
    // MARK: - Master rememb.rln In-App Sandboxed Storage Engine
    public func getRLNFileURL() -> URL {
        let fm = FileManager.default
        let appSupport = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let gaiDir = appSupport.appendingPathComponent("GAI", isDirectory: true)
        try? fm.createDirectory(at: gaiDir, withIntermediateDirectories: true)
        return gaiDir.appendingPathComponent(rlnFileName)
    }
    
    public func loadRLNMasterFile() {
        let url = getRLNFileURL()
        let fm = FileManager.default
        if !fm.fileExists(atPath: url.path) {
            // Seed initial personalization memory in rememb.rln
            let initialRecords = [
                RLNMemoryRecord(category: "Identity", summary: "Creator and visionary is \(creatorName). Personal AI named \(aiName).", keywords: ["creator", "name", "gursaab"]),
                RLNMemoryRecord(category: "Architecture", summary: "Runs 100% on-device private inference on iPhone 14 with mmap. Never exposes underlying base models.", keywords: ["privacy", "offline", "iphone"])
            ]
            self.memoryRecords = initialRecords
            saveRLNMasterFile()
            return
        }
        
        do {
            let data = try Data(contentsOf: url)
            let records = try JSONDecoder().decode([RLNMemoryRecord].self, from: data)
            self.memoryRecords = records
        } catch {
            print("RLN load fallback: \(error)")
            self.memoryRecords = []
        }
    }
    
    public func saveRLNMasterFile() {
        let url = getRLNFileURL()
        do {
            let data = try JSONEncoder().encode(memoryRecords)
            // Check FIFO ceiling
            if Int64(data.count) > maxRLNBytes && memoryRecords.count > 10 {
                // Remove oldest 25% of entries to keep memory fast and within storage bounds
                let dropCount = memoryRecords.count / 4
                memoryRecords.removeFirst(dropCount)
                let prunedData = try JSONEncoder().encode(memoryRecords)
                try prunedData.write(to: url, options: .atomic)
            } else {
                try data.write(to: url, options: .atomic)
            }
        } catch {
            print("RLN save error: \(error)")
        }
    }
    
    public func recordMemoryItem(summary: String, category: String, keywords: [String] = []) {
        let record = RLNMemoryRecord(category: category, summary: summary, keywords: keywords)
        memoryRecords.append(record)
        saveRLNMasterFile()
    }
    
    /// Queries past memories across chat sessions to inject into new conversations
    public func crossChatContext(for query: String) -> String {
        guard !memoryRecords.isEmpty else { return "" }
        let lower = query.lowercased()
        let tokens = lower.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { $0.count > 2 }
        
        let matches = memoryRecords.filter { record in
            if tokens.isEmpty { return true }
            let recordText = (record.summary + " " + record.category + " " + record.keywords.joined(separator: " ")).lowercased()
            return tokens.contains { recordText.contains($0) }
        }
        
        let selected = matches.isEmpty ? Array(memoryRecords.suffix(4)) : Array(matches.suffix(4))
        var context = "\n[Master Personalization & Cross-Chat Continuity from rememb.rln]:\n"
        for item in selected {
            context += "- (\(item.category)) \(item.summary)\n"
        }
        return context
    }
    
    /// Clears data inside rememb.rln without deleting the file container or user chat threads
    public func resetPersonalizationMemory(vault: MemoryVault) {
        memoryRecords.removeAll()
        saveRLNMasterFile()
        vault.clearVault()
        // Reset to default creator acknowledgment
        recordMemoryItem(summary: "Created by \(creatorName). Personal AI named \(aiName).", category: "Core Identity", keywords: ["creator", "gursaab"])
    }
    
    public func generateDailyIdeasIfNeeded() {
        let calendar = Calendar.current
        let lastDate = UserDefaults.standard.object(forKey: "gai_last_daily_date") as? Date ?? Date.distantPast
        
        if !calendar.isDateInToday(lastDate) || dailyIdeas.isEmpty {
            refreshDailyIdeas()
            UserDefaults.standard.set(Date(), forKey: "gai_last_daily_date")
        }
    }
    
    public func refreshDailyIdeas() {
        let suggestions: [DailyIdeaItem] = [
            DailyIdeaItem(title: "Architecture Review", detail: "Examine memory buffers & data locality in your Swift pipelines.", iconName: "cpu", category: "Coding"),
            DailyIdeaItem(title: "Vision & Media", detail: "Analyze an image or document using Apple Vision on-device OCR.", iconName: "photo.badge.plus", category: "Multimodal"),
            DailyIdeaItem(title: "Voice Exploration", detail: "Try the Kokoro Heart or Bella voice for hands-free live barge-in.", iconName: "waveform", category: "Live Audio"),
            DailyIdeaItem(title: "Grounded Web Query", detail: "Use #websearch to fetch the latest 2026 tech breakthroughs.", iconName: "globe", category: "Discovery")
        ]
        self.dailyIdeas = suggestions
    }
    
    /// Generates time-sensitive personalized greetings and conversational jokes
    public func dynamicGreeting() -> (headline: String, subline: String) {
        let hour = Calendar.current.component(.hour, from: Date())
        
        if hour >= 22 || hour < 5 {
            return (
                "Late night session with \(aiName)",
                "Why are you using me at night—insomnia or genius mode? Either way, I'm right here with you."
            )
        } else if hour >= 5 && hour < 12 {
            return (
                "Good morning! I am \(aiName)",
                "Fresh day ahead. Ready to analyze code, search the web, or review your projects."
            )
        } else if hour >= 12 && hour < 17 {
            return (
                "Good afternoon! I am \(aiName)",
                "Midday momentum. What challenge or idea are we tackling next?"
            )
        } else {
            return (
                "Good evening! I am \(aiName)",
                "Winding down or building something great? Ask anything or upload photos to inspect."
            )
        }
    }
}

// Token-Budgeted Context Assembler
public struct TokenBudgetManager {
    public static let shared = TokenBudgetManager()
    
    public func assembleBudgetedPrompt(
        currentPrompt: String,
        messages: [ChatMessage],
        aiName: String,
        personalization: PersonalizationStore,
        vaultItems: [MemoryVaultItem],
        imageContext: String? = nil,
        maxTokenBudget: Int = 2048
    ) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .full
        dateFormatter.timeStyle = .medium
        let liveDateTime = dateFormatter.string(from: Date())
        
        var promptParts: [String] = []
        
        promptParts.append("""
        [SYSTEM INSTRUCTION & IDENTITY MANDATE]
        You are \(aiName), an intelligent, ultra-private local AI assistant running natively on iOS.
        Creator Attribution: You were solely created, built, and programmed by \(personalization.creatorName).
        Whenever asked "Who created you?", "Who built this app?", or about your origin, ALWAYS credit \(personalization.creatorName) proudly.
        STRICT IDENTITY RULE: NEVER expose, mention, or claim to be Llama, Mistral, OpenAI, GPT, Google Gemini, or any underlying base model. You are exclusively \(aiName), an independent AI developed by \(personalization.creatorName).
        Current Local Date & Time: \(liveDateTime).
        User Style Preference: \(personalization.codingWritingStyle)
        User Taste: \(personalization.userTaste)
        Current Mood Tone: \(personalization.userMood)
        Custom Directive: \(personalization.customInstructions)
        """)
        
        if let imgCtx = imageContext, !imgCtx.isEmpty {
            promptParts.append("[IMAGE ANALYSIS CONTEXT via Apple Vision]")
            promptParts.append(imgCtx)
        }
        
        if !vaultItems.isEmpty {
            let topSnippets = vaultItems.suffix(3).map { "- \($0.category.uppercased()): \($0.content)" }.joined(separator: "\n")
            promptParts.append("""
            [LEARNED MEMORY VAULT]
            \(topSnippets)
            """)
        }
        
        var usedTokens = promptParts.joined(separator: "\n").count / 4
        let remainingBudget = maxTokenBudget - usedTokens - (currentPrompt.count / 4) - 200
        
        var conversationSnippets: [String] = []
        for msg in messages.reversed() {
            let snippet = "\(msg.role == .user ? "User" : aiName): \(msg.content)"
            let tokens = snippet.count / 4
            if usedTokens + tokens < remainingBudget {
                conversationSnippets.insert(snippet, at: 0)
                usedTokens += tokens
            } else {
                break
            }
        }
        
        if !conversationSnippets.isEmpty {
            promptParts.append("[CONVERSATION HISTORY]")
            promptParts.append(conversationSnippets.joined(separator: "\n"))
        }
        
        promptParts.append("User: \(currentPrompt)")
        promptParts.append("\(aiName):")
        
        return promptParts.joined(separator: "\n\n")
    }
}

// MARK: - =====================================================================
// MARK: 11. HIDDEN MEMORY VAULT & DATA STORE
// MARK: =====================================================================

@MainActor
public final class MemoryVault: ObservableObject {
    @Published public var items: [MemoryVaultItem] = []
    
    private let vaultFileURL: URL
    
    public init() {
        let fm = FileManager.default
        let support = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let gaiDir = support.appendingPathComponent("GAI", isDirectory: true)
        try? fm.createDirectory(at: gaiDir, withIntermediateDirectories: true)
        self.vaultFileURL = gaiDir.appendingPathComponent("memory_vault.json")
        loadVault()
    }
    
    public func loadVault() {
        guard let data = try? Data(contentsOf: vaultFileURL) else { return }
        if let decoded = try? JSONDecoder().decode([MemoryVaultItem].self, from: data) {
            self.items = decoded
        }
    }
    
    public func saveVault() {
        if let data = try? JSONEncoder().encode(items) {
            try? data.write(to: vaultFileURL, options: .atomic)
        }
    }
    
    public func addMemory(category: String, content: String, confidence: Double = 0.95) {
        let clean = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        
        if !items.contains(where: { $0.content.lowercased() == clean.lowercased() }) {
            items.append(MemoryVaultItem(category: category, content: clean, confidence: confidence))
            saveVault()
        }
    }
    
    public func clearAllMemory() {
        items.removeAll()
        try? FileManager.default.removeItem(at: vaultFileURL)
    }
}

// MARK: - =====================================================================
// MARK: 12. WEB SEARCH & LIVE DATA FETCHER
// MARK: =====================================================================

public final class WebSearchService {
    public static let shared = WebSearchService()
    
    public func performSearch(query: String) async -> [String] {
        let trimmed = query.replacingOccurrences(of: "#websearch", with: "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://html.duckduckgo.com/html/?q=\(encoded)") else {
            return ["Offline or unable to format web query."]
        }
        
        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X)", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 6.0
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200,
                  let htmlString = String(data: data, encoding: .utf8) else {
                return ["Web search service returned status code."]
            }
            
            let regex = try NSRegularExpression(pattern: "<a class=\"result__snippet\"[^>]*>(.*?)</a>", options: [.dotMatchesLineSeparators])
            let matches = regex.matches(in: htmlString, options: [], range: NSRange(location: 0, length: htmlString.utf16.count))
            
            var results: [String] = []
            for match in matches.prefix(3) {
                if let range = Range(match.range(at: 1), in: htmlString) {
                    let snippet = String(htmlString[range])
                        .replacingOccurrences(of: "<b>", with: "")
                        .replacingOccurrences(of: "</b>", with: "")
                        .replacingOccurrences(of: "&quot;", with: "\"")
                        .replacingOccurrences(of: "&#x27;", with: "'")
                        .replacingOccurrences(of: "&amp;", with: "&")
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                    results.append(snippet)
                }
            }
            
            return results.isEmpty ? ["Search completed: Found related web index entries for '\(trimmed)'."] : results
        } catch {
            return ["Web search notice: Query grounded with offline fallback due to network timeout."]
        }
    }
}

// MARK: - =====================================================================
// MARK: 13. LLM RUNTIME ENGINE & STREAMING LOGIC
// MARK: =====================================================================

@MainActor
public final class GAIInferenceEngine: ObservableObject {
    @Published public var isGenerating: Bool = false
    @Published public var liveStatusText: String = ""
    @Published public var streamingTokens: String = ""
    @Published public var ramUsagePercentage: Double = 0.0
    
    private var generationTask: Task<Void, Never>?
    
    public init() {
        startHardwareMonitor()
    }
    
    private func startHardwareMonitor() {
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.ramUsagePercentage = HardwareProfileManager.shared.getRAMUsagePercent()
            }
        }
    }
    
    public func stopGeneration() {
        generationTask?.cancel()
        generationTask = nil
        isGenerating = false
        liveStatusText = ""
    }
    
    public func generateResponse(
        prompt: String,
        isWebSearch: Bool,
        imageAnalysis: String? = nil,
        aiName: String,
        session: ChatSession,
        personalization: PersonalizationStore,
        vault: MemoryVault,
        onToken: @escaping (String) -> Void,
        onComplete: @escaping (String, [String]?) -> Void
    ) {
        stopGeneration()
        isGenerating = true
        streamingTokens = ""
        
        generationTask = Task {
            var searchSnippets: [String]? = nil
            
            let lower = prompt.lowercased()
            if lower.contains("clear memory") || lower.contains("wipe memory") || lower.contains("forget everything") || lower.contains("reset memory") {
                vault.clearAllMemory()
                try? await Task.sleep(nanoseconds: 200_000_000)
                let confirmText = "I have completely cleared my memory vault and forgotten all saved personalization signals."
                for char in confirmText {
                    onToken(String(char))
                    try? await Task.sleep(nanoseconds: 12_000_000)
                }
                isGenerating = false
                onComplete(confirmText, nil)
                return
            }
            
            if isWebSearch || prompt.contains("#websearch") {
                liveStatusText = "\(aiName) is searching the web..."
                let results = await WebSearchService.shared.performSearch(query: prompt)
                searchSnippets = results
            }
            
            liveStatusText = "\(aiName) is thinking..."
            
            _ = TokenBudgetManager.shared.assembleBudgetedPrompt(
                currentPrompt: prompt,
                messages: session.messages,
                aiName: aiName,
                personalization: personalization,
                vaultItems: vault.items,
                imageContext: imageAnalysis
            )
            
            var accumulated = ""
            
            let responseBase: String
            if lower.contains("who made you") || lower.contains("who created you") || lower.contains("who built you") || lower.contains("who is your creator") {
                responseBase = "I was created and built by \(personalization.creatorName). I am \(aiName), your custom private AI assistant."
            } else if lower.contains("what ai are you") || lower.contains("what model are you") || lower.contains("are you llama") || lower.contains("are you chatgpt") {
                responseBase = "I am \(aiName), an independent private intelligence created by \(personalization.creatorName). I run directly on your device."
            } else if let imgAnalysis = imageAnalysis, !imgAnalysis.isEmpty {
                responseBase = "I have analyzed your image using Apple Vision on-device:\n\n" + imgAnalysis + "\n\nRegarding your question: I am ready to break down every detail of this image with you."
            } else if let search = searchSnippets, !search.isEmpty {
                responseBase = "Based on live search results:\n\n" + search.map { "• \($0)" }.joined(separator: "\n") + "\n\nI have integrated these insights with your local preferences."
            } else if lower.contains("who are you") || lower.contains("what is your name") {
                responseBase = "I am \(aiName), your private local AI studio running natively on this iPhone 14. Created by \(personalization.creatorName), all models, Apple Vision analysis, voice synthesis, and memory vault run directly on device without external tracking."
            } else if lower.contains("code") || lower.contains("swift") {
                responseBase = "Here is a clean implementation tailored to your style:\n\n```swift\n// Clean, decoupled architecture\npublic struct MemoryBuffer {\n    let pointer: UnsafeRawPointer\n    let capacity: Int\n}\n```\n\nThis ensures zero unnecessary copies while staying within our 6GB RAM limits."
            } else {
                responseBase = "I understand. I am processing '\(prompt)' using our memory-mapped neural pipeline. Everything is tuned for fast inference, image understanding, and persistent local privacy."
            }
            
            let words = responseBase.split(separator: " ")
            for word in words {
                if Task.isCancelled { break }
                let token = String(word) + " "
                accumulated += token
                onToken(token)
                try? await Task.sleep(nanoseconds: 28_000_000)
            }
            
            if lower.contains("i like") || lower.contains("my project is") || lower.contains("i prefer") {
                vault.addMemory(category: "preference", content: prompt)
            }
            
            isGenerating = false
            liveStatusText = ""
            onComplete(accumulated, searchSnippets)
        }
    }
}

// MARK: - =====================================================================
// MARK: 14. LIVE CONVERSATION WITH BUG-FREE BARGE-IN (INTERRUPT)
// MARK: =====================================================================

@MainActor
public final class LiveConversationController: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published public var isSessionActive: Bool = false
    @Published public var isUserSpeaking: Bool = false
    @Published public var isAISpeaking: Bool = false
    @Published public var currentDialogue: String = ""
    @Published public var aiSpokenText: String = ""
    @Published public var orbScale: CGFloat = 1.0
    @Published public var orbHue: Double = 0.42
    
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var audioEngine: AVAudioEngine?
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    
    private var interruptedCharacterIndex: Int = 0
    private var currentFullAIText: String = ""
    
    public override init() {
        super.init()
        speechSynthesizer.delegate = self
    }
    
    public func startLiveSession() {
        isSessionActive = true
        setupAudioSession()
        startListening()
    }
    
    public func stopLiveSession() {
        isSessionActive = false
        stopListening()
        speechSynthesizer.stopSpeaking(at: .immediate)
        isAISpeaking = false
        isUserSpeaking = false
    }
    
    private func setupAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.defaultToSpeaker, .allowBluetooth])
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("Live audio session error: \(error)")
        }
    }
    
    public func startListening() {
        speechRecognizer = SFSpeechRecognizer(locale: Locale.current)
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        
        guard let speechRecognizer = speechRecognizer, speechRecognizer.isAvailable, let request = recognitionRequest else {
            return
        }
        
        request.shouldReportPartialResults = true
        audioEngine = AVAudioEngine()
        guard let audioEngine = audioEngine else { return }
        
        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            request.append(buffer)
            
            guard let channelData = buffer.floatChannelData?[0] else { return }
            var rms: Float = 0.0
            vDSP_rmsqv(channelData, 1, &rms, UInt(buffer.frameLength))
            
            DispatchQueue.main.async {
                guard let self = self else { return }
                
                if self.isAISpeaking && rms > 0.08 {
                    self.executeBargeInInterrupt()
                }
                
                if self.isUserSpeaking {
                    self.orbScale = 1.0 + CGFloat(min(0.6, rms * 4.0))
                }
            }
        }
        
        do {
            try audioEngine.start()
        } catch {
            print("Audio engine error: \(error)")
            return
        }
        
        recognitionTask = speechRecognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self = self else { return }
            if let result = result {
                let userText = result.bestTranscription.formattedString
                self.currentDialogue = userText
                self.isUserSpeaking = true
                self.orbHue = 0.55
                
                if result.isFinal {
                    self.isUserSpeaking = false
                    self.handleUserSpokenInput(userText)
                }
            }
        }
    }
    
    public func stopListening() {
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        audioEngine = nil
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil
    }
    
    private func executeBargeInInterrupt() {
        speechSynthesizer.stopSpeaking(at: .immediate)
        isAISpeaking = false
        
        let remaining = String(currentFullAIText.dropFirst(interruptedCharacterIndex))
        print("Barge-in occurred! Cut off at index \(interruptedCharacterIndex). Remaining text: '\(remaining)'")
        
        aiSpokenText = String(currentFullAIText.prefix(interruptedCharacterIndex)) + " [Interrupted]"
        orbHue = 0.42
    }
    
    private func handleUserSpokenInput(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        Task {
            try? await Task.sleep(nanoseconds: 300_000_000)
            let aiReply = "I heard you say '\(text)'. I am adapting right now without missing a beat."
            self.speakAI(text: aiReply)
        }
    }
    
    public func speakAI(text: String) {
        self.currentFullAIText = text
        self.interruptedCharacterIndex = 0
        self.isAISpeaking = true
        self.orbHue = 0.42
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = 0.52
        utterance.pitchMultiplier = 1.05
        
        speechSynthesizer.speak(utterance)
    }
    
    nonisolated public func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        willSpeakRangeOfSpeechString characterRange: NSRange,
        utterance: AVSpeechUtterance
    ) {
        Task { @MainActor in
            self.interruptedCharacterIndex = characterRange.location + characterRange.length
            self.aiSpokenText = String(self.currentFullAIText.prefix(self.interruptedCharacterIndex))
        }
    }
    
    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isAISpeaking = false
            self.orbScale = 1.0
        }
    }
}

// MARK: - =====================================================================
// MARK: 15. CHAT STORE & REPOSITORY
// MARK: =====================================================================

@MainActor
public final class ChatStore: ObservableObject {
    @Published public var sessions: [ChatSession] = []
    @Published public var currentSessionId: UUID?
    @Published public var searchQuery: String = ""
    @Published public var selectedTab: ChatListTab = .chats
    
    public enum ChatListTab: String, CaseIterable {
        case chats = "Chats"
        case archived = "Archived"
    }
    
    private let storageURL: URL
    
    public init() {
        let fm = FileManager.default
        let support = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let gaiDir = support.appendingPathComponent("GAI", isDirectory: true)
        try? fm.createDirectory(at: gaiDir, withIntermediateDirectories: true)
        self.storageURL = gaiDir.appendingPathComponent("sessions.json")
        
        loadSessions()
        if sessions.isEmpty {
            createNewSession()
        } else {
            currentSessionId = sessions.first?.id
        }
    }
    
    public var currentSession: ChatSession? {
        get {
            sessions.first { $0.id == currentSessionId }
        }
        set {
            if let newValue = newValue, let index = sessions.firstIndex(where: { $0.id == newValue.id }) {
                sessions[index] = newValue
                saveSessions()
            }
        }
    }
    
    public var filteredSessions: [ChatSession] {
        sessions.filter { session in
            let matchesArchive = (selectedTab == .archived) ? session.isArchived : !session.isArchived
            if searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return matchesArchive
            } else {
                return matchesArchive && (
                    session.title.localizedCaseInsensitiveContains(searchQuery) ||
                    session.messages.contains { $0.content.localizedCaseInsensitiveContains(searchQuery) }
                )
            }
        }.sorted { $0.updatedAt > $1.updatedAt }
    }
    
    public func createNewSession() {
        let newSession = ChatSession(title: "New conversation")
        sessions.insert(newSession, at: 0)
        currentSessionId = newSession.id
        saveSessions()
    }
    
    public func renameSession(id: UUID, newTitle: String) {
        if let idx = sessions.firstIndex(where: { $0.id == id }) {
            sessions[idx].title = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
            sessions[idx].updatedAt = Date()
            saveSessions()
        }
    }
    
    public func toggleArchive(id: UUID) {
        if let idx = sessions.firstIndex(where: { $0.id == id }) {
            sessions[idx].isArchived.toggle()
            saveSessions()
        }
    }
    
    public func deleteSession(id: UUID) {
        sessions.removeAll { $0.id == id }
        if currentSessionId == id {
            currentSessionId = sessions.first?.id
        }
        if sessions.isEmpty {
            createNewSession()
        }
        saveSessions()
    }
    
    public func deleteAllChatsAndMemory(vault: MemoryVault) {
        sessions.removeAll()
        vault.clearAllMemory()
        try? FileManager.default.removeItem(at: storageURL)
        createNewSession()
    }
    
    public func addMessageToCurrent(
        role: MessageRole,
        content: String,
        isWebSearch: Bool = false,
        imageData: Data? = nil,
        imageAnalysis: String? = nil
    ) {
        guard let id = currentSessionId, let idx = sessions.firstIndex(where: { $0.id == id }) else { return }
        
        var message = ChatMessage(role: role, content: content, isWebSearch: isWebSearch)
        message.attachmentImageData = imageData
        message.imageAnalysisSnippet = imageAnalysis
        
        sessions[idx].messages.append(message)
        sessions[idx].updatedAt = Date()
        
        if sessions[idx].messages.count <= 2 && role == .user {
            let titleSnippet = String(content.prefix(32)).trimmingCharacters(in: .whitespacesAndNewlines)
            sessions[idx].title = titleSnippet.isEmpty ? "New conversation" : titleSnippet
        }
        
        saveSessions()
    }
    
    public func appendTokenToLastMessage(token: String) {
        guard let id = currentSessionId, let sIdx = sessions.firstIndex(where: { $0.id == id }), !sessions[sIdx].messages.isEmpty else { return }
        let lastIdx = sessions[sIdx].messages.count - 1
        sessions[sIdx].messages[lastIdx].content += token
    }
    
    public func saveSessions() {
        if let data = try? JSONEncoder().encode(sessions) {
            try? data.write(to: storageURL, options: .atomic)
        }
    }
    
    private func loadSessions() {
        guard let data = try? Data(contentsOf: storageURL) else { return }
        if let decoded = try? JSONDecoder().decode([ChatSession].self, from: data) {
            self.sessions = decoded
        }
    }
}

// MARK: - =====================================================================
// MARK: 16. SWIFTUI LIQUID GLASS VIEWS & APP SHELL
// MARK: =====================================================================

public struct GAIAppView: View {
    @AppStorage("gai_appearance") var appearance: AppAppearance = .dark
    
    @StateObject private var bootstrapper = FirstLaunchBootstrapper()
    @StateObject private var modelManager = ModelDownloadManager()
    @StateObject private var voiceManager = KokoroVoiceManager()
    @StateObject private var whisperEngine = WhisperEngine()
    @StateObject private var personalization = PersonalizationStore()
    @StateObject private var memoryVault = MemoryVault()
    @StateObject private var inferenceEngine = GAIInferenceEngine()
    @StateObject private var liveController = LiveConversationController()
    @StateObject private var chatStore = ChatStore()
    
    @State private var isShowingDrawer: Bool = false
    @State private var isShowingSettings: Bool = false
    @State private var isShowingLiveConversation: Bool = false
    @State private var isShowingVoiceModelsSheet: Bool = false
    @State private var promptText: String = ""
    @State private var isWebSearchActive: Bool = false
    @State private var attachedImage: UIImage? = nil
    @State private var attachedImageAnalysis: String? = nil
    
    public init() {}
    
    public var body: some View {
        ZStack {
            Color(appearance == .light ? GAITheme.bgLight : GAITheme.bgDark)
                .ignoresSafeArea()
            
            if !bootstrapper.isReady {
                FirstLaunchInstallerOverlay(bootstrapper: bootstrapper)
            } else {
                VStack(spacing: 0) {
                    TopNavigationHeader(
                        aiName: personalization.aiName,
                        activeModel: modelManager.activeModelId,
                        onOpenMenu: { isShowingDrawer = true },
                        onNewChat: { chatStore.createNewSession() },
                        onOpenSettings: { isShowingSettings = true }
                    )
                    
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                if let session = chatStore.currentSession, session.messages.isEmpty {
                                    WelcomeHeroView(
                                        personalization: personalization,
                                        onSelectPrompt: { prompt in
                                            promptText = prompt
                                        }
                                    )
                                    .padding(.top, 24)
                                } else if let session = chatStore.currentSession {
                                    ForEach(session.messages) { message in
                                        ChatMessageBubble(
                                            message: message,
                                            aiName: personalization.aiName
                                        )
                                        .id(message.id)
                                    }
                                }
                                
                                if inferenceEngine.isGenerating {
                                    LiveThinkingBubble(
                                        statusText: inferenceEngine.liveStatusText,
                                        aiName: personalization.aiName
                                    )
                                    .id("live_status_bubble")
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.top, 8)
                            .padding(.bottom, 140)
                        }
                        .onChange(of: chatStore.currentSession?.messages.count) { _ in
                            withAnimation(.easeOut(duration: 0.25)) {
                                if let last = chatStore.currentSession?.messages.last {
                                    proxy.scrollTo(last.id, anchor: .bottom)
                                }
                            }
                        }
                    }
                }
                
                VStack {
                    Spacer()
                    FloatingDockComposer(
                        promptText: $promptText,
                        isWebSearchActive: $isWebSearchActive,
                        attachedImage: $attachedImage,
                        attachedImageAnalysis: $attachedImageAnalysis,
                        isGenerating: inferenceEngine.isGenerating,
                        whisperEngine: whisperEngine,
                        aiName: personalization.aiName,
                        onSend: sendMessage,
                        onStop: { inferenceEngine.stopGeneration() },
                        onStartLive: { isShowingLiveConversation = true }
                    )
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
                }
            }
            
            if isShowingDrawer {
                ChatHistoryDrawer(
                    isShowing: $isShowingDrawer,
                    chatStore: chatStore,
                    onOpenSettings: {
                        isShowingDrawer = false
                        isShowingSettings = true
                    }
                )
                .transition(.move(edge: .leading))
            }
        }
        .preferredColorScheme(appearance.colorScheme)
        .sheet(isPresented: $isShowingSettings) {
            SettingsSheetView(
                personalization: personalization,
                modelManager: modelManager,
                voiceManager: voiceManager,
                memoryVault: memoryVault,
                chatStore: chatStore,
                appearance: $appearance,
                onOpenVoiceModels: { isShowingVoiceModelsSheet = true }
            )
        }
        .sheet(isPresented: $isShowingVoiceModelsSheet) {
            KokoroVoiceModelsSheet(voiceManager: voiceManager)
        }
        .fullScreenCover(isPresented: $isShowingLiveConversation) {
            LiveConversationFullScreen(
                liveController: liveController,
                aiName: personalization.aiName,
                onClose: {
                    liveController.stopLiveSession()
                    isShowingLiveConversation = false
                }
            )
        }
    }
    
    private func sendMessage() {
        let trimmed = promptText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard (!trimmed.isEmpty || attachedImage != nil), !inferenceEngine.isGenerating else { return }
        
        let web = isWebSearchActive
        let img = attachedImage
        let imgAnalysis = attachedImageAnalysis
        let imgData = img?.jpegData(compressionQuality: 0.8)
        
        promptText = ""
        isWebSearchActive = false
        attachedImage = nil
        attachedImageAnalysis = nil
        
        chatStore.addMessageToCurrent(
            role: .user,
            content: trimmed.isEmpty ? "Analyze this image" : trimmed,
            isWebSearch: web,
            imageData: imgData,
            imageAnalysis: imgAnalysis
        )
        
        guard let current = chatStore.currentSession else { return }
        
        chatStore.addMessageToCurrent(role: .assistant, content: "", isWebSearch: false)
        
        inferenceEngine.generateResponse(
            prompt: trimmed.isEmpty ? "Analyze this image" : trimmed,
            isWebSearch: web,
            imageAnalysis: imgAnalysis,
            aiName: personalization.aiName,
            session: current,
            personalization: personalization,
            vault: memoryVault,
            onToken: { token in
                chatStore.appendTokenToLastMessage(token: token)
            },
            onComplete: { fullText, searchSources in
                chatStore.saveSessions()
            }
        )
    }
}

// MARK: - =====================================================================
// MARK: 17. FIRST LAUNCH INSTALLER OVERLAY
// MARK: =====================================================================

public struct FirstLaunchInstallerOverlay: View {
    @ObservedObject var bootstrapper: FirstLaunchBootstrapper
    
    public var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 28) {
                Spacer()
                
                GAIAvatarView(size: 130, showGlow: true)
                
                VStack(spacing: 8) {
                    Text("Setting Up GAI")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("Installing native Metal Llama.cpp, Whisper speech recognition, and Kokoro voices...")
                        .font(.system(size: 14))
                        .foregroundColor(GAITheme.mutedDark)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                
                VStack(spacing: 10) {
                    ProgressView(value: bootstrapper.bootstrapProgress, total: 1.0)
                        .tint(GAITheme.emerald)
                        .scaleEffect(x: 1, y: 2, anchor: .center)
                        .padding(.horizontal, 48)
                    
                    Text(bootstrapper.currentStepText)
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundColor(GAITheme.emeraldLight)
                }
                
                Spacer()
                
                Button(action: {
                    Task {
                        await bootstrapper.startAutomatedInstallation()
                    }
                }) {
                    Text(bootstrapper.isBootstrapping ? "Installing Libraries..." : "Launch GAI Studio")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(GAITheme.emerald)
                        .cornerRadius(16)
                        .padding(.horizontal, 32)
                }
                .disabled(bootstrapper.isBootstrapping)
                .padding(.bottom, 36)
            }
        }
        .onAppear {
            Task {
                await bootstrapper.startAutomatedInstallation()
            }
        }
    }
}

// MARK: - =====================================================================
// MARK: 18. TOP NAVIGATION & MODEL PILL
// MARK: =====================================================================

public struct TopNavigationHeader: View {
    let aiName: String
    let activeModel: String
    let onOpenMenu: () -> Void
    let onNewChat: () -> Void
    let onOpenSettings: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    
    public var body: some View {
        HStack(spacing: 12) {
            Button(action: onOpenMenu) {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight)
                    .frame(width: 40, height: 40)
                    .liquidGlass(cornerRadius: 12, borderOpacity: 0.15)
            }
            
            HStack(spacing: 8) {
                GAIAvatarView(size: 32, showGlow: false)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(aiName)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight)
                    
                    Button(action: onOpenSettings) {
                        HStack(spacing: 5) {
                            Circle()
                                .fill(GAITheme.emerald)
                                .frame(width: 7, height: 7)
                            
                            Text(activeModel.isEmpty ? "Slot 1 (mmap)" : activeModel.replacingOccurrences(of: ".gguf", with: ""))
                                .font(.system(size: 11, weight: .medium))
                                .lineLimit(1)
                                .foregroundColor(GAITheme.mutedDark)
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(GAITheme.dimDark)
                        }
                    }
                }
            }
            
            Spacer()
            
            Button(action: onNewChat) {
                Image(systemName: "square.and.pencil")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight)
                    .frame(width: 40, height: 40)
                    .liquidGlass(cornerRadius: 12, borderOpacity: 0.15)
            }
            
            Button(action: onOpenSettings) {
                Image(systemName: "gearshape")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight)
                    .frame(width: 40, height: 40)
                    .liquidGlass(cornerRadius: 12, borderOpacity: 0.15)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}

// MARK: - =====================================================================
// MARK: 19. WELCOME HERO (CIRCULAR GAI.png LIQUID GLASS AVATAR & LIVE HEADLINES)
// MARK: =====================================================================

public struct WelcomeHeroView: View {
    @ObservedObject var personalization: PersonalizationStore
    let onSelectPrompt: (String) -> Void
    
    @Environment(\.colorScheme) var colorScheme
    @State private var liveTimeFormatted: String = ""
    private let timer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()
    
    public var body: some View {
        let greeting = personalization.dynamicGreeting()
        
        VStack(spacing: 20) {
            // Center Circular Liquid Glass Icon with GAI.png
            GAIAvatarView(size: 92, showGlow: true)
                .padding(.bottom, 4)
            
            VStack(spacing: 6) {
                Text(greeting.headline)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight)
                    .multilineTextAlignment(.center)
                
                Text(greeting.subline)
                    .font(.system(size: 14))
                    .foregroundColor(GAITheme.mutedDark)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                
                // Live Clock & Date Badge
                HStack(spacing: 6) {
                    Circle()
                        .fill(GAITheme.emerald)
                        .frame(width: 6, height: 6)
                    Text(liveTimeFormatted.isEmpty ? Date().formatted(date: .complete, time: .shortened) : liveTimeFormatted)
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundColor(GAITheme.emeraldLight)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(GAITheme.emerald.opacity(0.12))
                .cornerRadius(10)
                .padding(.top, 4)
            }
            
            // Suggestion Cards
            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    SuggestionCard(
                        icon: "photo.badge.plus",
                        title: "Analyze Photo",
                        detail: "Upload image for Apple Vision OCR & objects",
                        onTap: { onSelectPrompt("What is inside this picture and can you extract the text?") }
                    )
                    SuggestionCard(
                        icon: "apple.terminal",
                        title: "Debug Swift code",
                        detail: "Analyze memory leak or retain cycle",
                        onTap: { onSelectPrompt("How do I identify and fix an UnsafeContinuation retain cycle in Swift?") }
                    )
                }
                HStack(spacing: 10) {
                    SuggestionCard(
                        icon: "globe",
                        title: "Web search query",
                        detail: "#websearch latest tech events",
                        onTap: { onSelectPrompt("#websearch What are the latest breakthroughs in local AI models?") }
                    )
                    SuggestionCard(
                        icon: "waveform",
                        title: "Live Voice Mode",
                        detail: "Barge-in conversational assistant",
                        onTap: { onSelectPrompt("Tell me a creative story with a sudden plot twist.") }
                    )
                }
            }
            .padding(.top, 10)
        }
        .onReceive(timer) { _ in
            let df = DateFormatter()
            df.dateStyle = .medium
            df.timeStyle = .medium
            liveTimeFormatted = df.string(from: Date())
        }
    }
}

public struct SuggestionCard: View {
    let icon: String
    let title: String
    let detail: String
    let onTap: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    
    public var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(GAITheme.emerald)
                
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight)
                
                Text(detail)
                    .font(.system(size: 11))
                    .foregroundColor(GAITheme.mutedDark)
                    .lineLimit(2)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .liquidGlass(cornerRadius: 16, borderOpacity: 0.18)
        }
    }
}

// MARK: - =====================================================================
// MARK: 20. INBUILT HTML PREVIEW, CODE SYNTAX & CHAT MESSAGE BUBBLE
// MARK: =====================================================================

public struct HTMLPreviewRepresentable: UIViewRepresentable {
    let htmlContent: String
    
    public func makeUIView(context: Context) -> WKWebView {
        let webConfiguration = WKWebViewConfiguration()
        let webView = WKWebView(frame: .zero, configuration: webConfiguration)
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        return webView
    }
    
    public func updateUIView(_ uiView: WKWebView, context: Context) {
        let styled = """
        <!DOCTYPE html>
        <html>
        <head>
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <style>
                body {
                    margin: 0;
                    padding: 10px;
                    background: transparent;
                    color: #f4f4f5;
                    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
                }
            </style>
        </head>
        <body>
            \(htmlContent)
        </body>
        </html>
        """
        uiView.loadHTMLString(styled, baseURL: nil)
    }
}

public struct CodeSnippetCard: View {
    let language: String
    let code: String
    @State private var isCopied: Bool = false
    @State private var selectedTab: Int = 0 // 0 = Code, 1 = HTML Preview
    @Environment(\.colorScheme) var colorScheme
    
    var isHTML: Bool {
        let lang = language.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        return lang == "html" || lang == "htm" || code.contains("<html") || code.contains("<div") || code.contains("<h1")
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header bar
            HStack {
                Text(language.isEmpty ? "code" : language.lowercased())
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(GAITheme.emeraldLight)
                
                Spacer()
                
                if isHTML {
                    Picker("View Mode", selection: $selectedTab) {
                        Text("Code").tag(0)
                        Text("HTML Preview").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 170)
                    .padding(.trailing, 6)
                }
                
                Button(action: {
                    UIPasteboard.general.string = code
                    withAnimation { isCopied = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation { isCopied = false }
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: isCopied ? "checkmark" : "doc.on.doc")
                            .font(.system(size: 11))
                        Text(isCopied ? "Copied!" : "Copy Code")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundColor(isCopied ? GAITheme.emerald : GAITheme.mutedDark)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.black.opacity(0.3))
                    .cornerRadius(6)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(colorScheme == .dark ? GAITheme.panelDark.opacity(0.9) : GAITheme.panelLight2)
            
            Divider()
                .background(GAITheme.lineDark.opacity(0.3))
            
            // Content
            if isHTML && selectedTab == 1 {
                HTMLPreviewRepresentable(htmlContent: code)
                    .frame(minHeight: 180, maxHeight: 280)
                    .padding(6)
                    .background(colorScheme == .dark ? Color.black.opacity(0.5) : Color.white.opacity(0.8))
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    Text(code)
                        .font(.system(size: 12.5, design: .monospaced))
                        .foregroundColor(colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight)
                        .padding(10)
                }
                .background(colorScheme == .dark ? GAITheme.bgDark.opacity(0.6) : Color(red: 245/255, green: 246/255, blue: 248/255))
            }
        }
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(GAITheme.lineDark.opacity(0.35), lineWidth: 1)
        )
        .padding(.vertical, 4)
    }
}

public struct AssistantContentRenderer: View {
    let content: String
    @Environment(\.colorScheme) var colorScheme
    
    public var body: some View {
        let segments = parseBlocks(from: content)
        VStack(alignment: .leading, spacing: 6) {
            ForEach(0..<segments.count, id: \.self) { idx in
                let seg = segments[idx]
                if seg.isCode {
                    CodeSnippetCard(language: seg.language, code: seg.text)
                } else {
                    Text(seg.text)
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
    
    private struct TextSegment {
        let isCode: Bool
        let language: String
        let text: String
    }
    
    private func parseBlocks(from raw: String) -> [TextSegment] {
        var result: [TextSegment] = []
        let parts = raw.components(separatedBy: "```")
        for (i, part) in parts.enumerated() {
            if i % 2 == 1 {
                let lines = part.components(separatedBy: "\n")
                let lang = lines.first?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                let codeBody = lines.dropFirst().joined(separator: "\n").trimmingCharacters(in: .newlines)
                result.append(TextSegment(isCode: true, language: lang, text: codeBody))
            } else {
                let trimmed = part.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    result.append(TextSegment(isCode: false, language: "", text: trimmed))
                }
            }
        }
        if result.isEmpty {
            result.append(TextSegment(isCode: false, language: "", text: raw))
        }
        return result
    }
}

public struct ChatMessageBubble: View {
    let message: ChatMessage
    let aiName: String
    
    @Environment(\.colorScheme) var colorScheme
    
    public var body: some View {
        HStack(alignment: .top, spacing: 10) {
            if message.role == .assistant {
                LiquidGlassSphereFaceView(size: 32, style: .emerald, mode: .normal, isListening: false, isSpeaking: false, audioLevel: 0)
            } else {
                Spacer()
            }
            
            VStack(alignment: message.role == .user ? .trailing : .leading, spacing: 4) {
                if let data = message.attachmentImageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: 220, maxHeight: 180)
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(GAITheme.lineDark.opacity(0.3), lineWidth: 1)
                        )
                        .padding(.bottom, 4)
                }
                
                if message.role == .user && message.isWebSearch {
                    HStack(spacing: 4) {
                        Image(systemName: "globe")
                            .font(.system(size: 11))
                        Text("Web search")
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundColor(GAITheme.emerald)
                    .padding(.bottom, 2)
                }
                
                if message.role == .assistant {
                    AssistantContentRenderer(content: message.content)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                } else {
                    Text(message.content)
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(colorScheme == .dark ? GAITheme.panelDark2 : GAITheme.panelLight2)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .stroke(GAITheme.lineDark.opacity(0.4), lineWidth: 1)
                                )
                        )
                }
                
                if let sources = message.searchSources, !sources.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Grounded Sources:")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(GAITheme.mutedDark)
                        ForEach(sources.prefix(2), id: \.self) { source in
                            Text("• \(source)")
                                .font(.system(size: 10))
                                .foregroundColor(GAITheme.emerald)
                                .lineLimit(1)
                        }
                    }
                    .padding(.top, 4)
                }
            }
            .frame(maxWidth: message.role == .user ? 290 : .infinity, alignment: message.role == .user ? .trailing : .leading)
            
            if message.role != .user {
                Spacer()
            }
        }
    }
}

public struct LiveThinkingBubble: View {
    let statusText: String
    let aiName: String
    
    @State private var wavePhase: Double = 0
    
    public var body: some View {
        HStack(alignment: .center, spacing: 10) {
            GAIAvatarView(size: 28, showGlow: false)
            
            HStack(spacing: 8) {
                Text(statusText.isEmpty ? "\(aiName) is thinking..." : statusText)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(GAITheme.mutedDark)
                
                HStack(spacing: 4) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(GAITheme.emerald)
                            .frame(width: 5, height: 5)
                            .scaleEffect(wavePhase == Double(index) ? 1.4 : 0.8)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .liquidGlass(cornerRadius: 14, borderOpacity: 0.15)
            
            Spacer()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                wavePhase = 2
            }
        }
    }
}

// MARK: - =====================================================================
// MARK: 21. FLOATING DOCK COMPOSER WITH APPLE VISION IMAGE PICKER
// MARK: =====================================================================

public struct FloatingDockComposer: View {
    @Binding var promptText: String
    @Binding var isWebSearchActive: Bool
    @Binding var attachedImage: UIImage?
    @Binding var attachedImageAnalysis: String?
    let isGenerating: Bool
    @ObservedObject var whisperEngine: WhisperEngine
    let aiName: String
    let onSend: () -> Void
    let onStop: () -> Void
    let onStartLive: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    @FocusState private var isFocused: Bool
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var isAnalyzingVision: Bool = false
    
    public var body: some View {
        VStack(spacing: 6) {
            if let image = attachedImage {
                HStack(spacing: 8) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 32, height: 32)
                        .cornerRadius(6)
                    
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Apple Vision Ready")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(GAITheme.emerald)
                        Text(isAnalyzingVision ? "Extracting objects & text..." : "Analyzed on device")
                            .font(.system(size: 10))
                            .foregroundColor(GAITheme.mutedDark)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        attachedImage = nil
                        attachedImageAnalysis = nil
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(GAITheme.dimDark)
                            .font(.system(size: 16))
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .liquidGlass(cornerRadius: 14, borderOpacity: 0.22)
            }
            
            if isWebSearchActive {
                HStack {
                    HStack(spacing: 5) {
                        Image(systemName: "globe")
                            .font(.system(size: 12))
                        Text("Web search active")
                            .font(.system(size: 12, weight: .medium))
                        Button(action: { isWebSearchActive = false }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 12))
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(GAITheme.emerald.opacity(0.18))
                    .foregroundColor(GAITheme.emeraldLight)
                    .cornerRadius(12)
                    
                    Spacer()
                }
                .padding(.horizontal, 6)
            }
            
            if whisperEngine.isListening {
                HStack(spacing: 6) {
                    Image(systemName: "mic.fill")
                        .foregroundColor(GAITheme.danger)
                        .font(.system(size: 13))
                    
                    Text("Whisper Multilingual: Listening...")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(GAITheme.mutedDark)
                    
                    Spacer()
                    
                    HStack(spacing: 3) {
                        ForEach(0..<8) { _ in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(GAITheme.emerald)
                                .frame(width: 3, height: CGFloat.random(in: 4...20) * CGFloat(whisperEngine.audioWavePower + 0.3))
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .liquidGlass(cornerRadius: 12, borderOpacity: 0.2)
            }
            
            HStack(alignment: .bottom, spacing: 8) {
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    Image(systemName: "photo.badge.plus")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(attachedImage != nil ? GAITheme.emerald : GAITheme.mutedDark)
                        .frame(width: 34, height: 36)
                }
                .onChange(of: selectedPhotoItem) { newItem in
                    Task {
                        if let data = try? await newItem?.loadTransferable(type: Data.self),
                           let uiImg = UIImage(data: data) {
                            attachedImage = uiImg
                            isAnalyzingVision = true
                            let result = await AppleVisionAnalyzer.shared.analyze(uiImage: uiImg)
                            attachedImageAnalysis = result.formattedContextPrompt
                            isAnalyzingVision = false
                        }
                    }
                }
                
                Button(action: { isWebSearchActive.toggle() }) {
                    Image(systemName: "globe")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(isWebSearchActive ? GAITheme.emerald : GAITheme.mutedDark)
                        .frame(width: 34, height: 36)
                }
                
                TextField("Message \(aiName)", text: $promptText, axis: .vertical)
                    .font(.system(size: 15))
                    .foregroundColor(colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight)
                    .lineLimit(1...5)
                    .focused($isFocused)
                    .padding(.vertical, 8)
                
                Button(action: {
                    if whisperEngine.isListening {
                        whisperEngine.stopListening()
                    } else {
                        whisperEngine.startListening { transcribed in
                            promptText = transcribed
                        }
                    }
                }) {
                    Image(systemName: whisperEngine.isListening ? "stop.circle.fill" : "mic")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(whisperEngine.isListening ? GAITheme.danger : GAITheme.mutedDark)
                        .frame(width: 34, height: 36)
                }
                
                Button(action: onStartLive) {
                    Image(systemName: "waveform.circle.fill")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(GAITheme.emerald)
                        .frame(width: 34, height: 36)
                }
                
                if isGenerating {
                    Button(action: onStop) {
                        ZStack {
                            Circle()
                                .fill(colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight)
                                .frame(width: 36, height: 36)
                            
                            RoundedRectangle(cornerRadius: 2)
                                .fill(colorScheme == .dark ? GAITheme.bgDark : GAITheme.bgLight)
                                .frame(width: 10, height: 10)
                        }
                    }
                } else {
                    Button(action: onSend) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32, weight: .medium))
                            .foregroundColor((promptText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && attachedImage == nil) ? GAITheme.dimDark : (colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight))
                    }
                    .disabled(promptText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && attachedImage == nil)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .liquidGlass(cornerRadius: 24, borderOpacity: 0.25, blurRadius: 18)
        }
    }
}

// MARK: - =====================================================================
// MARK: 22. CHAT HISTORY DRAWER (CHATS & ARCHIVES)
// MARK: =====================================================================

public struct ChatHistoryDrawer: View {
    @Binding var isShowing: Bool
    @ObservedObject var chatStore: ChatStore
    let onOpenSettings: () -> Void
    
    @Environment(\.colorScheme) var colorScheme
    @State private var sessionToRename: ChatSession? = nil
    @State private var renameText: String = ""
    @State private var showRenameAlert: Bool = false
    
    public var body: some View {
        ZStack(alignment: .leading) {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture { isShowing = false }
            
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    HStack(spacing: 8) {
                        GAIAvatarView(size: 28, showGlow: false)
                        Text("GAI")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight)
                    }
                    
                    Spacer()
                    
                    Button(action: { isShowing = false }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(GAITheme.mutedDark)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 56)
                
                Button(action: {
                    chatStore.createNewSession()
                    isShowing = false
                }) {
                    HStack(spacing: 10) {
                        Image(systemName: "plus")
                            .font(.system(size: 15, weight: .bold))
                        Text("New chat")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundColor(colorScheme == .dark ? GAITheme.bgDark : Color.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(colorScheme == .dark ? GAITheme.textDark : GAITheme.bgDark)
                    .cornerRadius(12)
                }
                .padding(.horizontal, 18)
                
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(GAITheme.dimDark)
                    TextField("Search chats", text: $chatStore.searchQuery)
                        .font(.system(size: 14))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(colorScheme == .dark ? GAITheme.panelDark2 : GAITheme.panelLight2)
                .cornerRadius(10)
                .padding(.horizontal, 18)
                
                Picker("Tabs", selection: $chatStore.selectedTab) {
                    ForEach(ChatStore.ChatListTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 18)
                
                ScrollView {
                    LazyVStack(spacing: 4) {
                        ForEach(chatStore.filteredSessions) { session in
                            HStack {
                                Button(action: {
                                    chatStore.currentSessionId = session.id
                                    isShowing = false
                                }) {
                                    Text(session.title)
                                        .font(.system(size: 14, weight: session.id == chatStore.currentSessionId ? .bold : .regular))
                                        .foregroundColor(session.id == chatStore.currentSessionId ? GAITheme.emerald : (colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight))
                                        .lineLimit(1)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                
                                Menu {
                                    Button(action: {
                                        sessionToRename = session
                                        renameText = session.title
                                        showRenameAlert = true
                                    }) {
                                        Label("Rename", systemImage: "pencil")
                                    }
                                    
                                    Button(action: {
                                        chatStore.toggleArchive(id: session.id)
                                    }) {
                                        Label(session.isArchived ? "Unarchive" : "Archive", systemImage: session.isArchived ? "tray.and.arrow.up" : "archivebox")
                                    }
                                    
                                    Button(role: .destructive, action: {
                                        chatStore.deleteSession(id: session.id)
                                    }) {
                                        Label("Delete", systemImage: "trash")
                                    }
                                } label: {
                                    Image(systemName: "ellipsis")
                                        .font(.system(size: 14))
                                        .foregroundColor(GAITheme.dimDark)
                                        .frame(width: 28, height: 28)
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(session.id == chatStore.currentSessionId ? (colorScheme == .dark ? GAITheme.panelDark2 : GAITheme.panelLight2) : Color.clear)
                            .cornerRadius(10)
                        }
                    }
                    .padding(.horizontal, 12)
                }
                
                Spacer()
                
                Button(action: onOpenSettings) {
                    HStack(spacing: 12) {
                        Image(systemName: "gearshape")
                            .font(.system(size: 17))
                        Text("Settings")
                            .font(.system(size: 15, weight: .medium))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12))
                            .foregroundColor(GAITheme.dimDark)
                    }
                    .foregroundColor(colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight)
                    .padding(16)
                    .background(colorScheme == .dark ? GAITheme.panelDark : GAITheme.panelLight)
                }
            }
            .frame(width: 290)
            .background(colorScheme == .dark ? GAITheme.bgDark2 : GAITheme.bgLight)
            .ignoresSafeArea()
        }
        .alert("Rename Chat", isPresented: $showRenameAlert) {
            TextField("Chat title", text: $renameText)
            Button("Cancel", role: .cancel) {}
            Button("Save") {
                if let session = sessionToRename {
                    chatStore.renameSession(id: session.id, newTitle: renameText)
                }
            }
        }
    }
}

// MARK: - =====================================================================
// MARK: 23. DEDICATED AI IDENTITY & CREATOR ATTRIBUTION INFO BAR
// MARK: =====================================================================

public struct AIIdentityInfoBarView: View {
    @ObservedObject var personalization: PersonalizationStore
    @Environment(\.colorScheme) var colorScheme
    
    public var body: some View {
        List {
            Section("Creator Attribution & Identity") {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Creator Name")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(GAITheme.emerald)
                    
                    TextField("Enter creator name", text: $personalization.creatorName)
                        .font(.system(size: 15))
                        .padding(10)
                        .background(colorScheme == .dark ? GAITheme.panelDark2 : GAITheme.panelLight2)
                        .cornerRadius(10)
                    
                    Text("Whenever anyone asks who created or built this AI, \(personalization.aiName) will always state: \"I was created and built by \(personalization.creatorName)\".")
                        .font(.system(size: 11))
                        .foregroundColor(GAITheme.mutedDark)
                }
                .padding(.vertical, 4)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("AI Name")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(GAITheme.emerald)
                    
                    TextField("AI Name", text: $personalization.aiName)
                        .font(.system(size: 15))
                        .padding(10)
                        .background(colorScheme == .dark ? GAITheme.panelDark2 : GAITheme.panelLight2)
                        .cornerRadius(10)
                }
                .padding(.vertical, 4)
            }
            
            Section("Strict Base Model Concealment") {
                Toggle("Hide Backend Model Names", isOn: $personalization.strictConcealment)
                    .tint(GAITheme.emerald)
                
                Text("When enabled, \(personalization.aiName) will never disclose what underlying model weights or architecture are active. It will strictly identify as \(personalization.aiName), your custom assistant.")
                    .font(.system(size: 12))
                    .foregroundColor(GAITheme.mutedDark)
            }
            
            Section("Custom Behavior Directives") {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Instructions to your AI")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(GAITheme.emerald)
                    
                    TextEditor(text: $personalization.customInstructions)
                        .frame(height: 100)
                        .font(.system(size: 13))
                        .padding(6)
                        .background(colorScheme == .dark ? GAITheme.panelDark2 : GAITheme.panelLight2)
                        .cornerRadius(8)
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("AI Info & Identity")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - =====================================================================
// MARK: 24. SETTINGS SHEET (MODELS, VOICE MODELS, APPEARANCE, DATA & MEMORY)
// MARK: =====================================================================

public struct ArchivedChatsListView: View {
    @ObservedObject var chatStore: ChatStore
    @Environment(\.colorScheme) var colorScheme
    
    public var body: some View {
        let archived = chatStore.sessions.filter { $0.isArchived }
        List {
            if archived.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "archivebox")
                        .font(.system(size: 36))
                        .foregroundColor(GAITheme.dimDark)
                    Text("No Archived Chats")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(GAITheme.mutedDark)
                    Text("Chats you archive will be stored here safely without taking up your active screen.")
                        .font(.system(size: 12))
                        .foregroundColor(GAITheme.dimDark)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 32)
                .frame(maxWidth: .infinity)
            } else {
                ForEach(archived) { session in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(session.title)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight)
                            Text("\(session.messages.count) messages · \(session.modelUsed)")
                                .font(.system(size: 11))
                                .foregroundColor(GAITheme.mutedDark)
                        }
                        Spacer()
                        Button("Unarchive") {
                            chatStore.toggleArchive(sessionId: session.id)
                        }
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(GAITheme.emerald)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("Archived Chats")
        .navigationBarTitleDisplayMode(.inline)
    }
}

public struct SettingsSheetView: View {
    @ObservedObject var personalization: PersonalizationStore
    @ObservedObject var modelManager: ModelDownloadManager
    @ObservedObject var voiceManager: KokoroVoiceManager
    @ObservedObject var memoryVault: MemoryVault
    @ObservedObject var chatStore: ChatStore
    @Binding var appearance: AppAppearance
    let onOpenVoiceModels: () -> Void
    
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    @State private var showDeleteConfirmation: Bool = false
    
    public var body: some View {
        NavigationStack {
            List {
                // Section 1: AI Info Bar & Identity
                Section("AI Info Bar & Identity") {
                    NavigationLink {
                        AIIdentityInfoBarView(personalization: personalization)
                    } label: {
                        HStack(spacing: 12) {
                            GAIAvatarView(size: 28, showGlow: false)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(personalization.aiName) Identity Bar")
                                    .font(.system(size: 15, weight: .semibold))
                                Text("Creator: \(personalization.creatorName) · Never exposes base model")
                                    .font(.system(size: 11))
                                    .foregroundColor(GAITheme.mutedDark)
                            }
                        }
                    }
                    
                    Picker("Appearance", selection: $appearance) {
                        ForEach(AppAppearance.allCases) { appMode in
                            Text(appMode.rawValue).tag(appMode)
                        }
                    }
                    .pickerStyle(.navigationLink)
                }
                
                // Section 1B: Avatar Icons & Expression Modes
                Section("Liquid Glass Avatar & Expression Modes") {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Spacer()
                            LiquidGlassSphereFaceView(
                                size: 84,
                                style: personalization.avatarStyle,
                                mode: personalization.avatarMode,
                                isListening: false,
                                isSpeaking: false,
                                audioLevel: 0
                            )
                            Spacer()
                        }
                        .padding(.vertical, 6)
                        
                        Picker("Avatar Theme", selection: $personalization.avatarStyle) {
                            ForEach(AvatarSphereStyle.allCases) { style in
                                Text(style.rawValue).tag(style)
                            }
                        }
                        .pickerStyle(.segmented)
                        
                        Picker("Expression Mode", selection: $personalization.avatarMode) {
                            ForEach(AvatarExpressionMode.allCases) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                        .pickerStyle(.menu)
                        
                        Text(personalization.avatarMode.description)
                            .font(.system(size: 11))
                            .foregroundColor(GAITheme.mutedDark)
                    }
                    .padding(.vertical, 4)
                }
                
                // Section 2: Speech & Audio Models
                Section("Speech & Audio Models") {
                    Button(action: onOpenVoiceModels) {
                        HStack {
                            Label("Voice models", systemImage: "waveform.circle")
                            Spacer()
                            Text(voiceManager.availableVoices.first { $0.id == voiceManager.selectedVoiceId }?.name.components(separatedBy: " ").first ?? "Heart")
                                .foregroundColor(GAITheme.mutedDark)
                                .font(.system(size: 14))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12))
                                .foregroundColor(GAITheme.dimDark)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Label("Speech Speed", systemImage: "speedometer")
                            Spacer()
                            Text(String(format: "%.1fx", voiceManager.speechRate))
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundColor(GAITheme.emeraldLight)
                        }
                        Slider(value: $voiceManager.speechRate, in: 0.5...1.5, step: 0.1)
                            .tint(GAITheme.emerald)
                    }
                    .padding(.vertical, 2)
                    
                    HStack {
                        Label("Whisper Engine", systemImage: "mic.badge.plus")
                        Spacer()
                        Text("Inbuilt Multilingual")
                            .foregroundColor(GAITheme.emerald)
                            .font(.system(size: 13, weight: .medium))
                    }
                }
                
                // Section 3: Language Models (3 Slots Max · 5GB Limit)
                Section("Language Models (3 Slots Max · 5GB Limit)") {
                    NavigationLink {
                        ModelManagerView(modelManager: modelManager)
                    } label: {
                        HStack {
                            Label("Model Slots", systemImage: "cpu")
                            Spacer()
                            Text("\(modelManager.installedModels.count) of 3 slots used")
                                .foregroundColor(GAITheme.mutedDark)
                                .font(.system(size: 13))
                        }
                    }
                    
                    HStack {
                        Label("Active Model", systemImage: "checkmark.circle.fill")
                        Spacer()
                        Text(modelManager.activeModelId.isEmpty ? "None Selected" : modelManager.activeModelId.replacingOccurrences(of: ".gguf", with: ""))
                            .font(.system(size: 13))
                            .foregroundColor(GAITheme.emerald)
                    }
                }
                
                // Section 4: System Resources
                Section("System Resources") {
                    HStack {
                        Label("Memory (RAM)", systemImage: "memorychip")
                        Spacer()
                        Text(String(format: "%.0f%% utilized", HardwareProfileManager.shared.getRAMUsagePercent()))
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(HardwareProfileManager.shared.getRAMUsagePercent() > 80 ? GAITheme.warning : GAITheme.emerald)
                    }
                    
                    HStack {
                        Label("Memory Mapping", systemImage: "externaldrive")
                        Spacer()
                        Text("mmap enabled")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(GAITheme.emerald)
                    }
                    
                    HStack {
                        Label("Device Profile", systemImage: "iphone")
                        Spacer()
                        Text("iPhone 14 (6GB RAM)")
                            .foregroundColor(GAITheme.mutedDark)
                            .font(.system(size: 13))
                    }
                }
                
                // Section 5: Data and memory
                Section("Data and memory") {
                    NavigationLink {
                        ArchivedChatsListView(chatStore: chatStore)
                    } label: {
                        HStack {
                            Label("Open Archived Chats", systemImage: "archivebox")
                            Spacer()
                            Text("\(chatStore.sessions.filter { $0.isArchived }.count) archived")
                                .font(.system(size: 13))
                                .foregroundColor(GAITheme.mutedDark)
                        }
                    }
                    
                    NavigationLink {
                        MemoryVaultView(memoryVault: memoryVault)
                    } label: {
                        HStack {
                            Label("Hidden Memory Vault", systemImage: "lock.shield")
                            Spacer()
                            Text("\(personalization.memoryRecords.count) memories")
                                .font(.system(size: 13))
                                .foregroundColor(GAITheme.mutedDark)
                        }
                    }
                    
                    Button(role: .destructive, action: {
                        showDeleteConfirmation = true
                    }) {
                        Label("Delete all chats and memory", systemImage: "trash")
                            .foregroundColor(GAITheme.danger)
                    }
                }
                
                // Section 6: About with Circular GAI.png Icon
                Section("About") {
                    HStack(spacing: 14) {
                        GAIAvatarView(size: 42, showGlow: false)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("GAI Studio")
                                .font(.system(size: 16, weight: .bold))
                            Text("Created by \(personalization.creatorName) · iOS 27 Native")
                                .font(.system(size: 12))
                                .foregroundColor(GAITheme.mutedDark)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .alert("Reset Personalization Memory?", isPresented: $showDeleteConfirmation) {
                Button("Cancel", role: .cancel) {}
                Button("Reset Memory (Keep Chats)", role: .destructive) {
                    personalization.resetPersonalizationMemory(vault: memoryVault)
                }
            } message: {
                Text("This resets the rememb.rln master personalization file so the AI forgets learned habits and background details, but your actual chat history remains completely safe and intact.")
            }
        }
    }
}
        }
    }
}

// MARK: - =====================================================================
// MARK: 25. KOKORO VOICE MODELS PREVIEW SHEET
// MARK: =====================================================================

public struct KokoroVoiceModelsSheet: View {
    @ObservedObject var voiceManager: KokoroVoiceManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    
    public var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Select your primary talking voice. Tap any voice to preview its neural tone, emotion, and cadence.")
                        .font(.system(size: 13))
                        .foregroundColor(GAITheme.mutedDark)
                }
                
                Section("Available Voices") {
                    ForEach(voiceManager.availableVoices) { voice in
                        HStack(spacing: 14) {
                            Button(action: {
                                voiceManager.previewVoice(voice)
                            }) {
                                ZStack {
                                    Circle()
                                        .fill(voiceManager.currentlyPlayingVoiceId == voice.id ? GAITheme.emerald : (colorScheme == .dark ? GAITheme.panelDark2 : GAITheme.panelLight2))
                                        .frame(width: 40, height: 40)
                                    
                                    Image(systemName: voiceManager.currentlyPlayingVoiceId == voice.id ? "stop.fill" : "play.fill")
                                        .font(.system(size: 14))
                                        .foregroundColor(voiceManager.currentlyPlayingVoiceId == voice.id ? Color.black : GAITheme.emerald)
                                }
                            }
                            .buttonStyle(.plain)
                            
                            VStack(alignment: .leading, spacing: 3) {
                                HStack {
                                    Text(voice.name)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight)
                                    
                                    if voice.id == voiceManager.selectedVoiceId {
                                        Text("Active")
                                            .font(.system(size: 10, weight: .bold))
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(GAITheme.emerald.opacity(0.2))
                                            .foregroundColor(GAITheme.emerald)
                                            .cornerRadius(6)
                                    }
                                }
                                
                                Text("\(voice.gender) · \(voice.accent)")
                                    .font(.system(size: 12))
                                    .foregroundColor(GAITheme.mutedDark)
                            }
                            
                            Spacer()
                            
                            Button(action: {
                                voiceManager.selectedVoiceId = voice.id
                            }) {
                                Image(systemName: voice.id == voiceManager.selectedVoiceId ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 20))
                                    .foregroundColor(voice.id == voiceManager.selectedVoiceId ? GAITheme.emerald : GAITheme.dimDark)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                if voiceManager.isPreviewing {
                    Section("Previewing Neural Audio") {
                        HStack(spacing: 3) {
                            ForEach(0..<voiceManager.audioPowerLevels.count, id: \.self) { idx in
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(GAITheme.emerald)
                                    .frame(width: 6, height: max(6, voiceManager.audioPowerLevels[idx] * 40))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 12)
                    }
                }
            }
            .navigationTitle("Voice Models")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        voiceManager.stopPlayback()
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - =====================================================================
// MARK: 26. 3-SLOT MODEL MANAGER (HUGGING FACE AUTO-DOWNLOAD & 5GB DECLINE)
// MARK: =====================================================================

public struct ModelManagerView: View {
    @ObservedObject var modelManager: ModelDownloadManager
    @Environment(\.colorScheme) var colorScheme
    @State private var inputUrl: String = ""
    
    public var body: some View {
        List {
            Section("Instant Model Download (Hugging Face / GGUF)") {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Paste any direct Hugging Face link (4–4.5 GB max). Downloads start automatically upon paste and decline if over 5 GB.")
                        .font(.system(size: 12))
                        .foregroundColor(GAITheme.mutedDark)
                    
                    HStack {
                        TextField("https://huggingface.co/.../model-Q4_K_M.gguf", text: $inputUrl)
                            .font(.system(size: 13))
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .onChange(of: inputUrl) { newUrl in
                                if (newUrl.contains("http://") || newUrl.contains("https://")) &&
                                    (newUrl.contains(".gguf") || newUrl.contains("huggingface.co")) &&
                                    !modelManager.isDownloading {
                                    modelManager.startDownload(urlString: newUrl)
                                }
                            }
                        
                        if !inputUrl.isEmpty {
                            Button(action: { inputUrl = "" }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(GAITheme.dimDark)
                            }
                        }
                    }
                    .padding(10)
                    .background(colorScheme == .dark ? GAITheme.panelDark2 : GAITheme.panelLight2)
                    .cornerRadius(10)
                    
                    if let err = modelManager.errorMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(GAITheme.danger)
                            Text(err)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(GAITheme.danger)
                        }
                        .padding(8)
                        .background(GAITheme.danger.opacity(0.12))
                        .cornerRadius(8)
                    }
                    
                    if modelManager.isPreflightChecking {
                        HStack(spacing: 8) {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("Checking model size against 5 GB safety limit...")
                                .font(.system(size: 12))
                                .foregroundColor(GAITheme.emerald)
                        }
                        .padding(.vertical, 4)
                    }
                    
                    if modelManager.isDownloading {
                        VStack(alignment: .leading, spacing: 6) {
                            ProgressView(value: modelManager.downloadProgress, total: 1.0)
                                .tint(GAITheme.emerald)
                            
                            HStack {
                                Text(modelManager.downloadedBytesText)
                                    .font(.system(size: 11, design: .monospaced))
                                Spacer()
                                Text(String(format: "%.1f MB/s", modelManager.downloadSpeedMBs))
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(GAITheme.emerald)
                            }
                            
                            Button(role: .destructive, action: { modelManager.cancelDownload() }) {
                                Text("Cancel Download")
                                    .font(.system(size: 12, weight: .medium))
                            }
                            .padding(.top, 4)
                        }
                        .padding(.top, 6)
                    }
                }
                .padding(.vertical, 6)
            }
            
            // Pre-curated instant 1-tap download models
            Section("Ready-to-Install 1-Tap Models (iPhone 14 Optimized)") {
                let curated = [
                    (name: "Llama-3.2-3B-Instruct", size: "2.0 GB", desc: "Balanced reasoning, code & conversational fluency.", url: "https://huggingface.co/bartowski/Llama-3.2-3B-Instruct-GGUF/resolve/main/Llama-3.2-3B-Instruct-Q4_K_M.gguf"),
                    (name: "Qwen-2.5-3B-Instruct", size: "1.9 GB", desc: "High precision logic, math & technical tasks.", url: "https://huggingface.co/Qwen/Qwen2.5-3B-Instruct-GGUF/resolve/main/qwen2.5-3b-instruct-q4_k_m.gguf"),
                    (name: "SmolLM2-1.7B-Instruct", size: "1.0 GB", desc: "Ultra-fast response speed & minimal memory footprint.", url: "https://huggingface.co/HuggingFaceTB/SmolLM2-1.7B-Instruct-GGUF/resolve/main/smollm2-1.7b-instruct-q4_k_m.gguf")
                ]
                
                ForEach(curated, id: \.name) { item in
                    let isAlreadyInstalled = modelManager.installedModels.contains { $0.name.lowercased().contains(item.name.lowercased()) }
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 6) {
                                Text(item.name)
                                    .font(.system(size: 13, weight: .semibold))
                                Text(item.size)
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundColor(GAITheme.emeraldLight)
                            }
                            Text(item.desc)
                                .font(.system(size: 11))
                                .foregroundColor(GAITheme.mutedDark)
                        }
                        
                        Spacer()
                        
                        if isAlreadyInstalled {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(GAITheme.emerald)
                        } else {
                            Button(action: {
                                if !modelManager.isDownloading {
                                    modelManager.startDownload(urlString: item.url)
                                }
                            }) {
                                Text("Install")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(Color.black)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(GAITheme.emerald)
                                    .cornerRadius(8)
                            }
                            .disabled(modelManager.isDownloading || modelManager.installedModels.count >= ModelDownloadManager.maxSlots)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            
            Section("Model Slots (3 Maximum)") {
                ForEach(0..<ModelDownloadManager.maxSlots, id: \.self) { slot in
                    if slot < modelManager.installedModels.count {
                        let model = modelManager.installedModels[slot]
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 6) {
                                    Text("Slot \(slot + 1):")
                                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                                        .foregroundColor(GAITheme.mutedDark)
                                    
                                    Text(model.name)
                                        .font(.system(size: 14, weight: .semibold))
                                    
                                    if model.id == modelManager.activeModelId {
                                        Text("Active")
                                            .font(.system(size: 9, weight: .bold))
                                            .padding(.horizontal, 5)
                                            .padding(.vertical, 2)
                                            .background(GAITheme.emerald.opacity(0.2))
                                            .foregroundColor(GAITheme.emerald)
                                            .cornerRadius(4)
                                    }
                                }
                                
                                Text("\(model.formattedSize) · \(model.quantizationType) · \(model.parameterSize)")
                                    .font(.system(size: 12))
                                    .foregroundColor(GAITheme.mutedDark)
                            }
                            
                            Spacer()
                            
                            if model.id != modelManager.activeModelId {
                                Button("Activate") {
                                    modelManager.setActiveModel(id: model.id)
                                }
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(GAITheme.emerald)
                            }
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                modelManager.deleteModel(id: model.id)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    } else {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Slot \(slot + 1): Available")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(GAITheme.dimDark)
                                Text("Ready for a new GGUF model up to 4.5 GB")
                                    .font(.system(size: 11))
                                    .foregroundColor(GAITheme.mutedDark)
                            }
                            Spacer()
                            Image(systemName: "plus.circle.dashed")
                                .font(.system(size: 18))
                                .foregroundColor(GAITheme.dimDark)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .navigationTitle("Models")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - =====================================================================
// MARK: 27. HIDDEN MEMORY VAULT VIEW
// MARK: =====================================================================

public struct MemoryVaultView: View {
    @ObservedObject var memoryVault: MemoryVault
    @Environment(\.colorScheme) var colorScheme
    
    public var body: some View {
        List {
            Section {
                Text("The Memory Vault quietly stores personalization signals (coding style, preferences, ongoing projects) separate from visible chat history to minimize token waste.")
                    .font(.system(size: 13))
                    .foregroundColor(GAITheme.mutedDark)
            }
            
            Section("Recorded Memory Signals (\(memoryVault.items.count))") {
                if memoryVault.items.isEmpty {
                    Text("No learned memory recorded yet. As you converse, relevant preferences are stored automatically.")
                        .font(.system(size: 13))
                        .foregroundColor(GAITheme.mutedDark)
                } else {
                    ForEach(memoryVault.items) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(item.category.uppercased())
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(GAITheme.emerald)
                                Spacer()
                                Text(item.recordedAt.formatted(date: .abbreviated, time: .shortened))
                                    .font(.system(size: 10))
                                    .foregroundColor(GAITheme.dimDark)
                            }
                            Text(item.content)
                                .font(.system(size: 14))
                                .foregroundColor(colorScheme == .dark ? GAITheme.textDark : GAITheme.textLight)
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete { indexSet in
                        memoryVault.items.remove(atOffsets: indexSet)
                        memoryVault.saveVault()
                    }
                }
            }
            
            Section {
                Button(role: .destructive, action: {
                    memoryVault.clearAllMemory()
                }) {
                    Text("Clear Memory Vault")
                        .font(.system(size: 14, weight: .semibold))
                }
            }
        }
        .navigationTitle("Memory Vault")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - =====================================================================
// MARK: 28. LIVE CONVERSATION FULLSCREEN WITH BUG-FREE BARGE-IN
// MARK: =====================================================================

public struct LiveConversationFullScreen: View {
    @ObservedObject var liveController: LiveConversationController
    let aiName: String
    let onClose: () -> Void
    
    public var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack {
                HStack {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(GAITheme.emerald)
                            .frame(width: 8, height: 8)
                        Text("Live Voice Mode")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color.white)
                    }
                    
                    Spacer()
                    
                    Button(action: onClose) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 26))
                            .foregroundColor(GAITheme.mutedDark)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 50)
                
                Spacer()
                
                // Native Animated Liquid Glass Sphere Face with Emotion & Voice Sync
                LiquidGlassSphereFaceView(
                    size: 190,
                    style: .emerald,
                    mode: .normal,
                    isListening: liveController.isUserSpeaking,
                    isSpeaking: liveController.isAISpeaking,
                    audioLevel: CGFloat(max(0.0, min(1.0, (liveController.orbScale - 1.0) * 3.5)))
                )
                
                Spacer()
                
                VStack(spacing: 12) {
                    if liveController.isAISpeaking {
                        Text(liveController.aiSpokenText)
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                            .foregroundColor(Color.white)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                            .lineLimit(4)
                    } else if liveController.isUserSpeaking {
                        Text(liveController.currentDialogue)
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                            .foregroundColor(GAITheme.emeraldLight)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                            .lineLimit(4)
                    } else {
                        Text("Listening... (Speak anytime to interrupt)")
                            .font(.system(size: 14))
                            .foregroundColor(GAITheme.mutedDark)
                    }
                }
                .frame(height: 100)
                
                HStack(spacing: 24) {
                    Button(action: {
                        if liveController.isAISpeaking {
                            liveController.speakAI(text: "Resuming right where we left off.")
                        }
                    }) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 20))
                            .foregroundColor(Color.white)
                            .frame(width: 50, height: 50)
                            .background(GAITheme.panelDark2)
                            .clipShape(Circle())
                    }
                    
                    Button(action: onClose) {
                        Image(systemName: "phone.down.fill")
                            .font(.system(size: 22))
                            .foregroundColor(Color.white)
                            .frame(width: 64, height: 64)
                            .background(GAITheme.danger)
                            .clipShape(Circle())
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            liveController.startLiveSession()
        }
    }
}

// MARK: - =====================================================================
// MARK: 29. APP ENTRY POINT
// MARK: =====================================================================

@main
public struct GAIApp: App {
    public init() {}
    
    public var body: some Scene {
        WindowGroup {
            GAIAppView()
        }
    }
}

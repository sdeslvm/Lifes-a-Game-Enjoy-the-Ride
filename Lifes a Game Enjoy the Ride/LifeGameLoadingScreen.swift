import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol LifeGameProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol LifeGameBackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Красивый экран загрузки

struct LifeGameLoadingOverlay<Background: View>: View, LifeGameProgressDisplayable {
    let progress: Double
    let backgroundView: Background
    
    var progressPercentage: Int { Int(progress * 100) }
    
    init(progress: Double, @ViewBuilder background: () -> Background) {
        self.progress = progress
        self.backgroundView = background()
    }
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                backgroundView
                content(in: geo)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
    
    private func content(in geometry: GeometryProxy) -> some View {
        let isLandscape = geometry.size.width > geometry.size.height
        
        return Group {
            if isLandscape {
                horizontalLayout(in: geometry)
            } else {
                verticalLayout(in: geometry)
            }
        }
    }
    
    private func verticalLayout(in geometry: GeometryProxy) -> some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Логотип и заголовок
            VStack(spacing: 20) {
                LifeGameLogoView()
                    .frame(width: 120, height: 120)
                
                Text("Life's a Game")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, Color(hex: "#F3D614")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 2)
                
                Text("Enjoy!")
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
                    .shadow(color: .black.opacity(0.2), radius: 1, x: 0, y: 1)
            }
            
            // Прогресс секция
            progressSection(width: geometry.size.width * 0.7)
            
            Spacer()
        }
        .padding(.horizontal, 20)
    }
    
    private func horizontalLayout(in geometry: GeometryProxy) -> some View {
        HStack(spacing: 60) {
            Spacer()
            
            // Логотип и заголовок
            VStack(spacing: 20) {
                LifeGameLogoView()
                    .frame(width: 100, height: 100)
                
                VStack(spacing: 8) {
                    Text("Life's a Game")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, Color(hex: "#F3D614")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 2)
                    
                    Text("Enjoy!")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                        .shadow(color: .black.opacity(0.2), radius: 1, x: 0, y: 1)
                }
            }
            
            // Прогресс секция
            progressSection(width: geometry.size.width * 0.3)
            
            Spacer()
        }
        .padding(.horizontal, 20)
    }
    
    private func progressSection(width: CGFloat) -> some View {
        VStack(spacing: 20) {
            // Процент загрузки
            Text("\(progressPercentage)%")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "#F3D614"), .white],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 2)
                .scaleEffect(1.0 + (progress * 0.1))
                .animation(.easeInOut(duration: 0.3), value: progress)
            
            // Прогресс бар
            LifeGameProgressBar(value: progress)
                .frame(width: width, height: 8)
            
            // Статус загрузки
            Text(loadingStatusText)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.7))
                .shadow(color: .black.opacity(0.2), radius: 1, x: 0, y: 1)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [.white.opacity(0.3), .clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
    }
    
    private var loadingStatusText: String {
        if progress < 0.2 {
            return "Loading."
        } else if progress < 0.4 {
            return "Loading.."
        } else if progress < 0.6 {
            return "Loading..."
        } else if progress < 0.8 {
            return "Almost...."
        } else {
            return "Wait..."
        }
    }
}

// MARK: - Красивый логотип

struct LifeGameLogoView: View {
    @State private var rotation: Double = 0
    
    var body: some View {
        ZStack {
            // Внешний круг
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [Color(hex: "#F3D614"), Color(hex: "#FF6B35")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 3
                )
                .frame(width: 120, height: 120)
                .rotationEffect(.degrees(rotation))
                .animation(.linear(duration: 3).repeatForever(autoreverses: false), value: rotation)
            
            // Внутренний круг
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(hex: "#F3D614").opacity(0.3), .clear],
                        center: .center,
                        startRadius: 20,
                        endRadius: 50
                    )
                )
                .frame(width: 100, height: 100)
            
            // Центральная иконка
            VStack(spacing: 2) {
                ForEach(0..<3) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(hex: "#F3D614"))
                        .frame(width: 20, height: 4)
                        .scaleEffect(1.0 + (Double(index) * 0.2))
                }
            }
        }
        .onAppear {
            rotation = 360
        }
    }
}

// MARK: - Фоновые представления

extension LifeGameLoadingOverlay where Background == LifeGameBackground {
    init(progress: Double) {
        self.init(progress: progress) { LifeGameBackground() }
    }
}

struct LifeGameBackground: View, LifeGameBackgroundProviding {
    func makeBackground() -> some View {
        ZStack {
            // Основной градиент
            LinearGradient(
                colors: [
                    Color(hex: "#1a1a2e"),
                    Color(hex: "#16213e"),
                    Color(hex: "#0f3460")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Анимированные частицы
            LifeGameParticlesView()
        }
    }
    
    var body: some View {
        makeBackground()
    }
}

// MARK: - Анимированные частицы

struct LifeGameParticlesView: View {
    @State private var particles: [Particle] = []
    
    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#F3D614").opacity(0.6), .clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: particle.size, height: particle.size)
                    .position(particle.position)
                    .opacity(particle.opacity)
                    .animation(.easeInOut(duration: particle.duration).repeatForever(autoreverses: true), value: particle.opacity)
            }
        }
        .onAppear {
            createParticles()
        }
    }
    
    private func createParticles() {
        for _ in 0..<15 {
            let particle = Particle()
            particles.append(particle)
        }
    }
}

struct Particle: Identifiable {
    let id = UUID()
    let position: CGPoint
    let size: CGFloat
    let opacity: Double
    let duration: Double
    
    init() {
        position = CGPoint(
            x: CGFloat.random(in: 0...UIScreen.main.bounds.width),
            y: CGFloat.random(in: 0...UIScreen.main.bounds.height)
        )
        size = CGFloat.random(in: 4...12)
        opacity = Double.random(in: 0.3...0.8)
        duration = Double.random(in: 2...4)
    }
}

// MARK: - Индикатор прогресса с анимацией

struct LifeGameProgressBar: View {
    let value: Double
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Фоновая дорожка
                RoundedRectangle(cornerRadius: 4)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(.white.opacity(0.2), lineWidth: 1)
                    )
                
                // Прогресс
                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#F3D614"), Color(hex: "#FF6B35")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: CGFloat(value) * geometry.size.width)
                    .animation(.easeInOut(duration: 0.3), value: value)
                    .overlay(
                        // Блики
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: [.white.opacity(0.3), .clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: CGFloat(value) * geometry.size.width)
                    )
            }
        }
    }
}

// MARK: - Превью

#Preview("Vertical") {
    LifeGameLoadingOverlay(progress: 0.65)
}

#Preview("Horizontal") {
    LifeGameLoadingOverlay(progress: 0.65)
        .previewInterfaceOrientation(.landscapeRight)
}

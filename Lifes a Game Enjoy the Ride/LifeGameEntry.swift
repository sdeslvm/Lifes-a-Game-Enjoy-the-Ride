import SwiftUI
import Foundation

struct LifeGameEntryScreen: View {
    @StateObject private var loader: LifeGameWebLoader

    init(loader: LifeGameWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            LifeGameWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                LifeGameProgressIndicator(value: percent)
            case .failure(let err):
                LifeGameErrorIndicator(err: err) // err теперь String
            case .noConnection:
                LifeGameOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct LifeGameProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            LifeGameLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct LifeGameErrorIndicator: View {
    let err: String // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct LifeGameOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
} 
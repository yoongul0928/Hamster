import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("Mouse Gesture Controller")
                .font(.title)
                .fontWeight(.bold)
            
            Text("마우스 가운데 버튼을 이용한 제스처 컨트롤")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Divider()
            
            VStack(alignment: .leading, spacing: 10) {
                Text("제스처 안내:")
                    .font(.headline)
                
                HStack {
                    Text("•")
                    Text("가운데 버튼 클릭 → 미션 컨트롤")
                }
                
                HStack {
                    Text("←")
                    Text("가운데 버튼 + 왼쪽 → 다음 데스크탑")
                }
                
                HStack {
                    Text("→")
                    Text("가운데 버튼 + 오른쪽 → 이전 데스크탑")
                }
                
                HStack {
                    Text("↑")
                    Text("가운데 버튼 + 위쪽 → 런치패드")
                }
                
                HStack {
                    Text("↓")
                    Text("가운데 버튼 + 아래쪽 → 바탕화면")
                }
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(10)
            
            Text("시스템 환경설정에서 접근성 권한을 허용해주세요.")
                .font(.caption)
                .foregroundColor(.orange)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(width: 400, height: 300)
    }
}
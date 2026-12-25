import SwiftUI

struct ContentView: View {
    @State private var showBoxes = true
    @State private var showLabels = true
    @State private var showRadar = true
    @State private var showAllies = true\n    @State private var integrity = SecurityIntegrity.verify()

    private var visibleTargets: [MockTarget] {
        MockWorld.targets.filter { showAllies || !$0.isAlly }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    header
                    statusPanel
                    previewPanel
                    integrityPanel
                    controlsPanel
                    targetList
                    footer
                }
                .padding(16)
            }
            .background(Color(red: 0.035, green: 0.045, blue: 0.07))
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("BeruXBoss").font(.system(size: 27, weight: .black, design: .rounded))
                Text("EXTERNAL • SIMULATION BUILD").font(.system(size: 10, weight: .bold, design: .monospaced)).tracking(1.5).foregroundStyle(.cyan)
            }
            Spacer()
            Image(systemName: "scope").font(.system(size: 25, weight: .semibold)).foregroundStyle(.cyan)
                .frame(width: 48, height: 48).background(.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
        }.foregroundStyle(.white)
    }

    private var statusPanel: some View {
        HStack(spacing: 12) {
            Circle().fill(.green).frame(width: 8, height: 8)
            VStack(alignment: .leading, spacing: 3) {
                Text("SIMULATION ACTIVE").font(.system(size: 11, weight: .bold, design: .monospaced)).foregroundStyle(.green)
                Text("Mock data only · No game connection").font(.system(size: 12)).foregroundStyle(.white.opacity(0.65))
            }
            Spacer()
            Text("DEMO").font(.system(size: 10, weight: .heavy, design: .monospaced)).padding(.horizontal, 9).padding(.vertical, 5).background(.green.opacity(0.14), in: Capsule()).foregroundStyle(.green)
        }.padding(14).background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 16))
    }

    private var integrityPanel: some View {
    HStack(spacing: 10) {
        Image(systemName: integrity.isValid ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
            .font(.system(size: 20))
            .foregroundStyle(integrity.isValid ? .green : .orange)
        VStack(alignment: .leading, spacing: 3) {
            Text(integrity.isValid ? "APP INTEGRITY: OK" : "INTEGRITY WARNING")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundStyle(integrity.isValid ? .green : .orange)
            Text(integrity.message)
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.6))
        }
        Spacer()
        Button {
            integrity = SecurityIntegrity.verify()
        } label: {
            Image(systemName: "arrow.clockwise")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.cyan)
                .padding(9)
                .background(.cyan.opacity(0.12), in: Circle())
        }
        .accessibilityLabel("Run integrity check again")
    }
    .padding(13)
    .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 16))
}

    private var previewPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("ESP PREVIEW").font(.system(size: 12, weight: .bold, design: .monospaced)).tracking(1)
                Spacer()
                Text("LOCAL CANVAS").font(.system(size: 9, weight: .semibold, design: .monospaced)).foregroundStyle(.white.opacity(0.4))
            }.foregroundStyle(.white.opacity(0.8))
            GeometryReader { proxy in
                ZStack {
                    RoundedRectangle(cornerRadius: 12).fill(Color(red: 0.04, green: 0.09, blue: 0.12))
                    Canvas { context, size in
                        var grid = Path()
                        stride(from: CGFloat(0), through: size.width, by: 24).forEach { x in
                            grid.move(to: CGPoint(x: x, y: 0)); grid.addLine(to: CGPoint(x: x, y: size.height))
                        }
                        stride(from: CGFloat(0), through: size.height, by: 24).forEach { y in
                            grid.move(to: CGPoint(x: 0, y: y)); grid.addLine(to: CGPoint(x: size.width, y: y))
                        }
                        context.stroke(grid, with: .color(.white.opacity(0.055)), lineWidth: 0.5)
                    }
                    if showBoxes {
                        ForEach(visibleTargets) { target in
                            let x = proxy.size.width * target.normalizedX
                            let y = proxy.size.height * target.normalizedY
                            let tint: Color = target.isAlly ? .cyan : .orange
                            RoundedRectangle(cornerRadius: 4).stroke(tint, lineWidth: 1.6)
                                .frame(width: 48, height: 66).position(x: x, y: y)
                            if showLabels {
                                VStack(spacing: 2) {
                                    Text(target.name).font(.system(size: 9, weight: .bold, design: .monospaced))
                                    Text("\(target.distance)m").font(.system(size: 9, weight: .medium, design: .monospaced))
                                }.foregroundStyle(tint).position(x: x, y: y - 43)
                            }
                        }
                    }
                    VStack {
                        HStack { Text("N").font(.system(size: 9, weight: .bold)); Spacer(); Text("SIMULATED SCENE").font(.system(size: 8, weight: .medium, design: .monospaced)) }
                        Spacer()
                        HStack { Text("X: 000  Y: 000"); Spacer(); Text("FPS: 60") }
                    }.font(.system(size: 9, design: .monospaced)).foregroundStyle(.white.opacity(0.35)).padding(10)
                }.clipShape(RoundedRectangle(cornerRadius: 12))
            }.frame(height: 260)
            HStack(spacing: 14) {
                legend(color: .orange, text: "TARGET")
                legend(color: .cyan, text: "ALLY")
                Spacer()
                if showRadar { Text("RADAR ON").font(.system(size: 9, weight: .bold, design: .monospaced)).foregroundStyle(.green) }
            }
        }.padding(14).background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 18))
    }

    private func legend(color: Color, text: String) -> some View {
        HStack(spacing: 5) { RoundedRectangle(cornerRadius: 2).fill(color).frame(width: 8, height: 8); Text(text).font(.system(size: 9, weight: .bold, design: .monospaced)).foregroundStyle(.white.opacity(0.65)) }
    }

    private var controlsPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("DISPLAY SETTINGS").font(.system(size: 12, weight: .bold, design: .monospaced)).tracking(1).foregroundStyle(.white.opacity(0.8))
            settingRow("ESP boxes", detail: "Draw simulated bounding boxes", value: $showBoxes)
            settingRow("Labels & distance", detail: "Show mock entity labels", value: $showLabels)
            settingRow("Radar indicator", detail: "Toggle radar status display", value: $showRadar)
            settingRow("Show allies", detail: "Include friendly mock entities", value: $showAllies)
        }.padding(14).background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 18))
    }

    private func settingRow(_ title: String, detail: String, value: Binding<Bool>) -> some View {
        Toggle(isOn: value) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 13, weight: .semibold)).foregroundStyle(.white)
                Text(detail).font(.system(size: 10)).foregroundStyle(.white.opacity(0.45))
            }
        }.tint(.cyan)
    }

    private var targetList: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("MOCK ENTITIES").font(.system(size: 12, weight: .bold, design: .monospaced)).tracking(1).foregroundStyle(.white.opacity(0.8))
                Spacer()
                Text("\(visibleTargets.count) RECORDS").font(.system(size: 9, weight: .bold, design: .monospaced)).foregroundStyle(.cyan)
            }
            ForEach(visibleTargets) { target in
                HStack(spacing: 10) {
                    Image(systemName: target.isAlly ? "shield.fill" : "scope").foregroundStyle(target.isAlly ? .cyan : .orange).frame(width: 28)
                    Text(target.name).font(.system(size: 12, weight: .semibold)).foregroundStyle(.white)
                    Spacer()
                    Text("\(target.distance)m").font(.system(size: 11, weight: .bold, design: .monospaced)).foregroundStyle(.white.opacity(0.65))
                    Text("\(Int(target.bearing))°").font(.system(size: 10, design: .monospaced)).foregroundStyle(.white.opacity(0.4)).frame(width: 38, alignment: .trailing)
                }.padding(10).background(Color.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 10))
            }
        }.padding(14).background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 18))
    }

    private var footer: some View {
        Text("PROTOTYPE ONLY  •  NO PROCESS ATTACHMENT  •  NO MEMORY ACCESS  •  NO GAME DATA")
            .font(.system(size: 8, weight: .medium, design: .monospaced)).multilineTextAlignment(.center).foregroundStyle(.white.opacity(0.32)).padding(.vertical, 8)
    }
}

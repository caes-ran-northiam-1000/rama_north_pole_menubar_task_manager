// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "rama_north_pole_menubar_task_manager",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "rama_north_pole_menubar_task_manager",
            path: "Sources/rama_north_pole_menubar_task_manager"
        )
    ]
)

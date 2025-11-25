// swift-tools-version: 5.9
import PackageDescription

let infoPlistPath = "Sources/MenuBarTimer/Info.plist"

let package = Package(
	name: "MenuBarTimer",
	platforms: [
		.macOS(.v13)
	],
	products: [
		.executable(name: "MenuBarTimer", targets: ["MenuBarTimer"])
	],
	targets: [
		.executableTarget(
			name: "MenuBarTimer",
			exclude: ["Info.plist"],
			linkerSettings: [
				.unsafeFlags(
					[
						"-Xlinker", "-sectcreate",
						"-Xlinker", "__TEXT",
						"-Xlinker", "__info_plist",
						"-Xlinker", infoPlistPath,
					],
					.when(platforms: [.macOS])
				)
			]
		)
	]
)

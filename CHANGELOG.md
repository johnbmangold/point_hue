# Changelog

## [1.2.0](https://github.com/johnbmangold/point_hue/compare/point_hue-v1.1.0...point_hue-v1.2.0) (2026-12-13)


### Features

* Add a comprehensive list of named colors to ColorExtension, upd… ([94c7705](https://github.com/johnbmangold/point_hue/commit/94c770551780d8bda50b7bcf8fc0842853ade416))
* Add a comprehensive list of named colors to ColorExtension, updating pubspec and tests. ([efaee22](https://github.com/johnbmangold/point_hue/commit/efaee225129bd785d4aaa44f4059512f9d67b3af))
* add app icons and configure their generation via flutter_launcher_icons. ([dbc25b1](https://github.com/johnbmangold/point_hue/commit/dbc25b164dc47d707f128cb63d33ab38e7a5db44))
* add Dependabot and GitHub Actions CI, and update Android app label ([afb921e](https://github.com/johnbmangold/point_hue/commit/afb921e5d556bfbedb587472c06f1b026e9c2a2a))
* Add GitHub Actions workflow for Play Store deployment and configure Android build for release signing. ([7680654](https://github.com/johnbmangold/point_hue/commit/76806546dfd0b2e770041f3d325bfc3d960ddc05))
* Add haptic feedback on color lock, remove image processing throttling, and refactor color repository tests. ([5ad57fb](https://github.com/johnbmangold/point_hue/commit/5ad57fbf29afd10e4f2e4ab7965b16ed91b65296))
* add pinch-to-zoom and tap-to-capture to camera view with triadic color harmonies ([28347ba](https://github.com/johnbmangold/point_hue/commit/28347ba6df39f5d3c23fc042c0c231dc03376cb0))
* add Release Please workflow and configuration ([b3019e5](https://github.com/johnbmangold/point_hue/commit/b3019e56032ca4a4ea7cff2f7913097fa3eb31b0))
* Add wakelock to prevent the screen from sleeping while the camera view is active. ([fe3bf64](https://github.com/johnbmangold/point_hue/commit/fe3bf64b489dc16dc1b9ff945561afca7e22ed26))
* Enable Shorebird by adding its configuration, including it as an asset, and requesting internet permission. ([18c1241](https://github.com/johnbmangold/point_hue/commit/18c1241b861d108d49d6103cf04cf65726f7a60b))
* Enhance camera color detection by supporting YUV and BGRA image formats, refactor camera stream initialization, and add VS Code launch configurations. ([22d2e21](https://github.com/johnbmangold/point_hue/commit/22d2e213922b2d4c9508924822595bee258c5570))
* enhance color models, theme styling, and search capabilities ([b7f5512](https://github.com/johnbmangold/point_hue/commit/b7f5512aa37e81c298b63756d8839c0097d4f7f4))
* enhance ColorDetailScreen UI and implement camera lifecycle man… ([ad9bfbe](https://github.com/johnbmangold/point_hue/commit/ad9bfbe76539fbfbce95a6f18351f4c3fcaff2fd))
* enhance ColorDetailScreen UI and implement camera lifecycle management for improved stability. ([8b6a45e](https://github.com/johnbmangold/point_hue/commit/8b6a45e0311fc9fdc317faf3f38a05db79655deb))
* Implement automatic version bumping and committing in `pubspec.yaml`, update workflow permissions to write, and remove redundant build number from AAB build command. ([56cb354](https://github.com/johnbmangold/point_hue/commit/56cb354b779db9b66f9e363bcf3a8c4c47c5491d))
* Implement camera integration for color detection and introduce color library management with persistence. ([d1d11ad](https://github.com/johnbmangold/point_hue/commit/d1d11adebeb0ce1c9d730d3943d5e955100e4d4a))
* implement camera permission handling for iOS. ([3983554](https://github.com/johnbmangold/point_hue/commit/3983554cfdb7138da8f48300549d9eb1c12e5739))
* Implement camera switching with back camera default, update app assets, and refine project dependencies. ([4b7c020](https://github.com/johnbmangold/point_hue/commit/4b7c0200c99f6d2da9ce6cfda873cff85b508762))
* Implement CIELAB-based color naming with an expanded color dictionary and tests, and update camera resolution to very high. ([2232034](https://github.com/johnbmangold/point_hue/commit/22320349ec238c3eddaf2c5f1cadda82fe13da12))
* Implement custom splash screen with a new logo and dark background. ([57facb3](https://github.com/johnbmangold/point_hue/commit/57facb3e0901b9eb78551cf803e4ae241ab41477))
* Implement native Android 12+ splash screen with custom logo and background, replacing `flutter_native_splash` dependency. ([f2b0e7c](https://github.com/johnbmangold/point_hue/commit/f2b0e7cfe29aaaad9d7b58f1c635af09b94a0e17))
* Improve color detection accuracy by averaging pixels and matching to a named color, and add image processing throttling. ([b6caa6c](https://github.com/johnbmangold/point_hue/commit/b6caa6c61315b6b3d6515af08663b45e9039d87d))
* Increment app version to 1.1.0 and simplify AAB build number ge… ([6b1f26c](https://github.com/johnbmangold/point_hue/commit/6b1f26c9c5e4eddd1e0ab598b71f334f50b36c00))
* Increment app version to 1.1.0 and simplify AAB build number generation in CI to use GitHub run number. ([2c161cc](https://github.com/johnbmangold/point_hue/commit/2c161cc86ba232ef1eabb641e5d93099ff6b9bdb))
* migrate UI components to material_ui package and update SDK requirements ([4b3c3f3](https://github.com/johnbmangold/point_hue/commit/4b3c3f3de42c7d7943bc3862925f0c020d84e7ff))
* remove 'Aqua' from the named colors map ([93893ae](https://github.com/johnbmangold/point_hue/commit/93893ae6a5e9abd648e815a9c5b2ba92f8da285f))


### Bug Fixes

* handle route transitions and animations correctly in camera and color views ([ef3cc77](https://github.com/johnbmangold/point_hue/commit/ef3cc77ed8c72d1bbbf40a389b34117b9235d7c9))
* Update Play Store deployment workflow to use `serviceAccountJsonPlainText` for service account key. ([7095414](https://github.com/johnbmangold/point_hue/commit/7095414496ccf6ed55ff7d470a56ceddaa74fb97))

import Flutter
import UIKit
import Photos
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let messenger = engineBridge.applicationRegistrar.messenger()
    let channel = FlutterMethodChannel(name: "cleanify_new/vision", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      if call.method == "fileSizes" {
        guard let ids = call.arguments as? [String] else {
          result(FlutterMethodNotImplemented)
          return
        }
        DispatchQueue.global(qos: .userInitiated).async {
          let out = AppDelegate.fileSizes(ids)
          DispatchQueue.main.async { result(out) }
        }
        return
      }
      if call.method == "storage" {
        DispatchQueue.global(qos: .userInitiated).async {
          let out = AppDelegate.storageInfo()
          DispatchQueue.main.async { result(out) }
        }
        return
      }
      guard call.method == "featurePrints",
            let ids = call.arguments as? [String] else {
        result(FlutterMethodNotImplemented)
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        let options = PHImageRequestOptions()
        options.isSynchronous = true
        options.isNetworkAccessAllowed = false
        options.deliveryMode = .highQualityFormat
        options.resizeMode = .fast
        var output: [String: FlutterStandardTypedData] = [:]
        let assets = PHAsset.fetchAssets(withLocalIdentifiers: ids, options: nil)
        assets.enumerateObjects { asset, _, _ in
          autoreleasepool {
            PHImageManager.default().requestImage(
              for: asset, targetSize: CGSize(width: 224, height: 224),
              contentMode: .aspectFit, options: options
            ) { image, _ in
              guard let cg = image?.cgImage else { return }
              let request = VNGenerateImageFeaturePrintRequest()
              do {
                try VNImageRequestHandler(cgImage: cg).perform([request])
                guard let observation = request.results?.first as? VNFeaturePrintObservation,
                      observation.elementType == .float else { return }
                output[asset.localIdentifier] = FlutterStandardTypedData(bytes: observation.data)
              } catch {}
            }
          }
        }
        DispatchQueue.main.async { result(output) }
      }
    }
  }

  /// Dung lượng thiết bị: tổng và còn trống (byte). "Còn trống" dùng
  /// volumeAvailableCapacityForImportantUsage, khớp số iOS hiện trong Cài đặt.
  private static func storageInfo() -> [String: Int] {
    var out: [String: Int] = [:]
    let url = URL(fileURLWithPath: NSHomeDirectory())
    if let v = try? url.resourceValues(forKeys: [
      .volumeTotalCapacityKey, .volumeAvailableCapacityForImportantUsageKey,
    ]) {
      if let t = v.volumeTotalCapacity { out["total"] = t }
      if let f = v.volumeAvailableCapacityForImportantUsage { out["free"] = Int(f) }
    }
    return out
  }

  /// Dung lượng thật của từng ảnh (byte), cộng mọi resource của asset (ảnh gốc
  /// + bản đã chỉnh nếu có). Ảnh chỉ nằm trên iCloud mà chưa tải về vẫn có số.
  private static func fileSizes(_ ids: [String]) -> [String: Int] {
    var out: [String: Int] = [:]
    let assets = PHAsset.fetchAssets(withLocalIdentifiers: ids, options: nil)
    assets.enumerateObjects { asset, _, _ in
      var total = 0
      for r in PHAssetResource.assetResources(for: asset) {
        if let n = r.value(forKey: "fileSize") as? NSNumber { total += n.intValue }
      }
      if total > 0 { out[asset.localIdentifier] = total }
    }
    return out
  }
}

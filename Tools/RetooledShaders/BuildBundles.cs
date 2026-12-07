using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build;
using UnityEngine;
using UnityEngine.Rendering;

public static class BuildBundles
{
    public static void Run()
    {
        const BuildTarget target = BuildTarget.StandaloneWindows64;
        PlayerSettings.SetUseDefaultGraphicsAPIs(target, false);
        PlayerSettings.SetGraphicsAPIs(target, new[]
        {
            GraphicsDeviceType.Vulkan,
            GraphicsDeviceType.Direct3D11
        });
        PlayerSettings.SetScriptingBackend(NamedBuildTarget.Standalone, ScriptingImplementation.CoreCLR);
        PlayerSettings.colorSpace = ColorSpace.Gamma;
        AssetDatabase.SaveAssets();

        var bundles = new[]
        {
            Bundle("tushaders-universal.ssf", "Surface", name =>
                name == "TU-Metallic" || name == "TU-Specular" || name == "TU-Legacy"),
            Bundle("tushaders-transparent.ssf", "Surface", name =>
                name.StartsWith("TU-Transparent-", StringComparison.Ordinal)),
            Bundle("tushaders-icons.ssf", "Surface", name =>
                name.StartsWith("TU-Icon-", StringComparison.Ordinal)),
            Bundle("tu-skyboxshader.ssf", "Surface", name => name == "TU-Skybox"),
            Bundle("sstushaders-universal.ssf", "Legacy", name =>
                name != "SSTU-PBR-Masked-Editor" && name != "SSTU-PBR-StockMetallicDiffuse"
                && name != "SSTU-PBR-StockMetallicBumpedMasked"),
            Bundle("sstu-stock-metallic.ssf", "Legacy", name =>
                name == "SSTU-PBR-StockMetallicDiffuse" || name == "SSTU-PBR-StockMetallicBumpedMasked")
        };
        if (bundles.Sum(bundle => bundle.assetNames.Length) != 23
            || bundles.Any(bundle => bundle.assetNames.Length == 0))
            throw new InvalidOperationException("Expected 23 shaders across six nonempty bundles.");

        string output = Path.GetFullPath("../Bundles");
        Directory.CreateDirectory(output);
        var options = BuildAssetBundleOptions.StrictMode | BuildAssetBundleOptions.ChunkBasedCompression
            | BuildAssetBundleOptions.ForceRebuildAssetBundle;
        var manifest = BuildPipeline.BuildAssetBundles(output, bundles, options, target);
        if (manifest == null || manifest.GetAllAssetBundles().Length != bundles.Length)
            throw new InvalidOperationException("The Retooled shader bundle build did not complete.");

        Debug.Log($"RETOOLED_BUNDLES_BUILT {output}");
    }
    private static AssetBundleBuild Bundle(string bundleName, string folder, Func<string, bool> include)
    {
        return new AssetBundleBuild
        {
            assetBundleName = bundleName,
            assetNames = Directory.GetFiles($"Assets/{folder}", "*.shader")
                .Where(path => include(Path.GetFileNameWithoutExtension(path)))
                .Select(path => path.Replace('\\', '/')).OrderBy(path => path, StringComparer.Ordinal).ToArray()
        };
    }
}

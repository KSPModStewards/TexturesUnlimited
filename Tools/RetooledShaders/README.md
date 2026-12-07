# Shader bundles for KSP Retooled

This optional build produces the five Textures Unlimited shader bundles and a supplemental bundle for two legacy SSTU shaders. The output contains Vulkan and Direct3D 11 programs for 23 shaders.

`StockMetallicDiffuse` was restored from commit `42349e0`. `StockMetallicBumpedMasked` is a compatibility implementation based on `StockMetallicBumped` and the property names in the released shader. The supplemental bundle has its own ModuleManager configuration. The compatibility shader loaded in Retooled, and the aircraft used for the visual test did not use it.

In Retooled, the Airbus x770 showed the expected metallic reflections in the hangar with the rebuilt bundles. The Player loaded all 23 named shaders.

## Build on Windows

Run this script with the Unity 6000.7.0b11 editor used by KSP Retooled.

```powershell
.\Tools\RetooledShaders\Build-RetooledShaders.ps1 -UnityEditor 'C:\Unity\6000.7.0b11\Editor\Unity.exe' -OutputDirectory 'C:\Temp\RetooledShaders'
```

The script uses a separate Unity project and writes the installation layout under the output directory's `GameData`. With KSP Retooled closed, back up the corresponding existing bundles and copy this layout over its `GameData`.

These bundles target the Unity 6.7 Retooled Player. The stock KSP release continues to use the original Unity project and release bundles.

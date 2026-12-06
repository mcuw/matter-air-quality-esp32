# Patches for esp-matter / connectedhomeip

The CI workflow applies every `connectedhomeip-*.patch` in this directory to
`$ESP_MATTER_PATH/connectedhomeip/connectedhomeip` after checking out esp-matter.
For local builds apply them manually:

```
cd $ESP_MATTER_PATH/connectedhomeip/connectedhomeip
git apply /path/to/this/repo/patches/connectedhomeip-*.patch
```

| Patch | Purpose |
|---|---|
| `connectedhomeip-nvs-hmac.patch` | `ConfigurationManagerImpl::Init()` only supports NVS encryption with an `nvs_keys` partition. With `CONFIG_NVS_SEC_KEY_PROTECT_USING_HMAC` the patch reads the NVS keys via the HMAC-based default security scheme (eFuse key) instead. |

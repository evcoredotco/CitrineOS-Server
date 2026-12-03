# Patches to citrineos-core

`scripts.d/apply-patches.sh` (or `make patch`) applies these patches to the
`citrineos-core` submodule. CI applies them before it installs and builds.
Each patch fixes a defect in the pinned CitrineOS release. Remove a patch
when the submodule moves to a release that has the fix.

| Patch | Defect | Found |
| --- | --- | --- |
| `0001-evdriver-authorize-ocpp-2.1.patch` | CitrineOS 1.8.4 handles Authorize for OCPP 2.0.1 only. An OCPP 2.1 station gets the CallError "No handler found for action: Authorize at module evdriver", so it cannot start a transaction. The patch registers the handler for every 2.x version (`OCPP_2_VER_LIST`), like the other 2.x handlers. | 2026-12-02, virtual-evse phase 1 spike with EVerest |

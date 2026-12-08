# Notices

## HMG-API

The `wireless-carplay-and-aa` module contains source adapted from [HMG-API](https://github.com/VysseCodes/HMG-API) by VysseCodes, licensed AGPL-3.0. Its Dalvik hook loader, wireless projection hooks, native patch recipes, and AAC/Opus converter are included with modifications identified in source comments. The HMG-API app, daemon, and generic mod engine are not included.

## Open-HMG and Danpung

Android Auto's turn-ahead icon set, left-hand-traffic roundabout handling and the one-second reroute "Recalculating..." state are translated from [Open-HMG hmgapi-wireless-cp-aa](https://github.com/Open-HMG/hmgapi-wireless-cp-aa) 2.2.0 (AGPL-3.0). `AaTbtSupport` follows that module's stock-library MD5 gate. `AaReconnect` follows its 3.0 hotspot-return rule (Park.java) without the car-event half. Danpung 0.9.5-r5 (AGPL-3.0) was read as a reference for the Android Auto connection/session lifecycle; its Car Control, DPI/buffer/version settings and raw-tap diagnostics are not included because they require its HKMC_GPM Smali and native version-request patches. Every adapted file carries a "Modified by HMG-Seogaemo" or "Adapted by HMG-Seogaemo" header.

## CarPlay turns and Naver lanes

CarPlay's waiting-for-details, shown-maneuver clearing, roundabout exit 0 and no-side ramp behaviour are translated from [Open-HMG hmgapi-wireless-cp-aa](https://github.com/Open-HMG/hmgapi-wireless-cp-aa) `release/3.0`. The side-street sector algorithm follows HMG_Phone_Projection_TBT PhoneJunction (AGPL-3.0), adapted there from BeegSchmooze/Lambda-Carplay-AA-Bridge LeafiaCpTurn (GPL-3.0). Naver Map lane tolerance and the linked-lane window fallback are our own implementation, informed by the lane fields already parsed here; no decoder source was copied.

## NEMESIS

HMG-Seogaemo installs through [NEMESIS](https://github.com/xwtk/hmg_nemesis) by xwtk, licensed AGPL-3.0. NEMESIS is a required package manager and root command provider; its source is not copied into the wireless module.

## HMG Leafia Plus and Xposed

HMG-API credits [HMG Leafia Plus](https://github.com/VysseCodes/HMG-Leafia-Plus) for the original wireless CarPlay bridge, native patch recipes, and audio converter lineage. HMG-API's Dalvik hook design follows Xposed for Android 4.x; no Xposed source is included here. See HMG-API's upstream `NOTICE.md` for its attributions.

This module's copied and adapted AGPL-3.0 code requires AGPL-3.0-compatible distribution of the combined project and its Corresponding Source. The project owner must settle the repository's licensing before release; this notice does not change or add a root `LICENSE`.

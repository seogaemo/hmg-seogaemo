Status: current — open verification and development items.

# Backlog: checks and planned work

**Maintenance rule.** To-do list, not history. Delete an item in the commit that completes it (merged, or verified on the car); record lasting findings in the linked topic doc. New items need enough context and links for an agent without the session.

Car baseline (reference car; the package itself is not tied to it): Ioniq 5 KOR (NEEV.KOR.\*.260902), NEMESIS + HMG-Seogaemo only. The car runs a 2026-11-06/07 main package installed over adb (APK 0.1.31) with every module bundled and wireless CarPlay on the core hook host; check `hmg-seogaemo-root <id> status` for module states before a session. Developer mode on (`persist.hmg_seogaemo.dev=1`); adb at `192.168.0.1:5555` over the CarPlay hotspot, or the router address while the built-in Wi-Fi client is on; `/data/local/tmp/nemesis-d` present (recreate with `adb shell cp /system/xbin/nemesis /data/local/tmp/nemesis-d` if missing).

Local evidence (gitignored, owner's Mac): `tmp/car-sessions/2026-11-04-tbt/` (live logcat, USB export with `diagnostics/tbt/`, `analysis/` reports); `tmp/car-sessions/2026-11-05-drive/` (0.1.28 drive logcat, exports, `drive-notes.txt` with the lane-injection results). Lane injection tool: `tmp/lane-probe/` (`lanes.sh`, `trailer.sh`, `LaneProbe call <method> <ints>`).

## 1. CarPlay turn-by-turn follow-ups

Background: `carplay-tbt-learnings.md`, `carplay-tbt-external-research.md` (0x5204 layout, ManeuverType enum, icon codes), `wireless-carplay-and-aa.md` (observation records, developer toggle `persist.hmg_seogaemo.dev`, Dalvik cross-dex rule), runtime contract "Turn-by-turn observation records and `tbt-reset`".

- [ ] **Maneuver → icon table from field data.** NAVER Map (via CarPlay) sends no exit
  angle; type-based arrows now cover 1/2/47–50. Review the recorded combinations and
  instruction texts (`tbt-icons.txt`/journal in exports) and refine: type 0 with
  junction=1 exit=180 (roundabout, icon 102), 4 U-turn, 13/14 keep, 53, ramps/exits.
  Third-party reference (reference only, do not copy):
  owner upload `nav_mapping.py` (HKMC `Navigation$DisplayType`, 81-byte lane struct
  incl. bitmasks at 0x43–0x50).
- [ ] **TBT icons from firmware (ramps/roundabout); verify on car.** Icon 8 (none) and highway 160–165 are car-verified (`cluster-tbt-icons.md`). Firmware: highway entry/exit use 160–165 (not only 81/82/86), still to be used by `exactIcon`; roundabout has a main family (96/97/99/100/102/104/105/107) and an alternate-side family (192/193/195/196/198/200/201/203). Extending `exactIcon`/ramp/roundabout needs the phone-side driving-side/alt-side selector; verify against firmware analysis and drive logs first.
- [ ] **Verify CarPlay lane output end-to-end on a drive.** Cluster side car-verified parked
  2026-11-06 by frame injection (`tmp/lane-probe/step.sh`): white/blue/grey slots in one
  lane, `updateRemainDis` 300 m / 1.2 km, an empty `0xF1` frame removes strip and box. Still open (needs real phone lane data): `CpTurns`
  (`LaneGlyphs`, `laneValues`, `sendLaneDist`) turns NAVER/Apple lanes into the right
  pairs/colours (status 1 route arrow white, blue only on NAVER's status 2 lane), the box tracks the turn distance.
- [ ] **CarPlay altScreen (iOS-rendered cluster video) research record.** Kept separate
  from the junction view: document altScreen (display type 111) declaration,
  negotiation, stream format and what iOS renders, even if this cluster cannot
  consume it, since another surface may. In progress (local):
  `tmp/analysis/carplay-altscreen/` (sources: DiPlay `tmp/DiPlay-src`, offline dump).
  Move lasting findings into a topic doc when done.
- [ ] **CarPlay turn-type gaps from the r8.2 comparison (verify on a drive).** Two small
  behaviour changes in `CpGuidance.stock`, not seen on a car: a U-turn with an explicit exit
  angle under 158 degrees keeps the projection icon, and a turn type 1/2 in a roundabout with an
  explicit non-zero exit angle sends 32/33 at that clock position. No recorded NAVER maneuver
  has either (exit angle always 0, roundabouts are type 0 / junction 1 / exit 180); an Apple
  Maps drive through a roundabout would show them. Open, needs a car photo set: plain turns at
  20, 30, 60, 75, 105 and 150 degrees (stock directions are 45 degree steps only), and whether
  a NAVER roundabout (type 0) should draw the AR roundabout.
- [ ] **Verify CarPlay stock-format guidance on a drive.** Implemented
  ([cluster-ar-view.md](cluster-ar-view.md), [hud-hologram.md](hud-hologram.md),
  [hud-junction-view.md](hud-junction-view.md)); the six guidance map points reflect on the car.
  First drive (2026-11-07, 0.1.36): AR, hologram and junction pictures appear with the right
  direction, but junction lane counts did not match the road (a two-lane picture on a one-lane
  ramp), arrival showed no flag, and a five-lane split (1-3 straight, 4 overpass, 5 right) showed
  a right Y then a left Y. Since then keeps send no stock shape, junction pictures are exits only
  with exact lane counts and exit-edge recommended lanes, and arrival sends the flag.
  Check next: exit junction pictures match the road (lane count, side) and appear often enough;
  destination flag; route search 9 / 10 text (the phone may not send the Loading/Rerouting
  states); 19/20 lane-change exits; the trap bar falls with distance and a real camera record
  takes it over; clears after the maneuver, on reroute, guidance end and disconnect; idle compass
  at the end; `stop()` does not race stock navigation
  resuming its own guidance.
- [ ] **Verify Android Auto lanes on a drive (next beta).** Offline fix, see
  [wireless-carplay-and-aa.md](wireless-carplay-and-aa.md) "Android Auto lanes". With a phone
  that sends lanes (Google Maps; NAVER/T map/Kakao may send none): the strip appears on the
  cluster and HUD and stays (refresh every 750 ms), the route arrow is white, the other
  arrows/lanes grey (like a CarPlay status 1 / status 0 lane; never blue), multi-arrow lanes show pairs, the box beside it shows the turn distance,
  everything clears at arrival and when the car's navigation takes over. If no strip: developer
  mode on, pull logcat (`AALANES event 34 [...]` per lane change, `NAVDUMP` the phone's state when the library dumps it) and the USB export.
- [ ] **Verify Android Auto guidance stability on a drive (developer mode on).**
  `AaTurns` heartbeat, guide-lost watchdog and `AATRACE` trace, see
  [wireless-carplay-and-aa.md](wireless-carplay-and-aa.md) "Android Auto lanes" (Stability).
  Pull logcat (`AATRACE`, `AALANES`, `NAVDUMP`) from one real route with each phone app:
  (1) `flip n` lines and the cluster photo at that moment: if turns alternate, port the
  arbitration (not before); (2) `quiet N ms, ended by ...` gaps while stopped at a light:
  if gaps near or over 120 s occur on a live route, raise `GUIDE_LOST_MS`, if never over ~30 s consider
  60 s; (3) stop at a light for a minute: the turn, lanes and HUD list stay (heartbeat resend),
  the cluster does not blank; (4) end navigation on the phone without a status (kill the map app):
  the cluster and HUD clear after 120 s, and show again if the app resumes; (5) lanes: if the
  `NAVDUMP` text shows the steps, look whether lanes ever sit on a step after the first while step 0 has none
  (then a native steps loop, same `test/aalanes` rigor, and a hidden lane box for later steps); (6) the
  lane box equals the turn distance at three lane junctions.
- [ ] **Verify Android Auto stock-format turns on a drive.** `AaGuidance` (policy in
  [cluster-ar-view.md](cluster-ar-view.md#android-auto-policy)): AR view and hologram near turns,
  U-turns, exits and roundabouts with the right direction; the bar falls with distance and gives
  the stock bar back; 10 during rerouting clears on the new route; destination side / flag.
  Still CarPlay only: HUD junction pictures and lane-change exits 19 / 20 (AA lanes carry no
  recommendation we decode yet).
- [ ] **Map app in observation keys.** Record the route-guidance SourceName (NAVER,
  Apple Maps, Kakao, …) with each observation; apps differ (angles, types).
- [ ] **Status "unknown" with a second DiPO record.** `HmgSeogaemoProjectionRuntime`
  status can report `native.libCarPlayCore.so=registered waiting for library` from a
  second DiPO record in the same boot; base readiness on the process that loaded the
  libraries.
- [ ] **Transient "assets unreadable" during reapply.** `status` reports failed while
  `put_assets` is still writing recipes (seen right after `nemesis install --update`);
  report in-progress instead, or make status wait for the operation lock.
- [ ] **Trip distance vs next-turn distance.** `updateTBTSubInfo` carries remaining
  trip distance (km, 0.1 steps); confirm on the cluster/HUD which field shows the
  next-turn distance and that units switch correctly under 1 km.
- [ ] **Pull the decrypted stock navigation engine from the car (read-only).** `libExSLNavi.so` (and other native libs of `com.mnsoft.navi`, e.g. under `/data/app-lib/`) is missing from the 2026-11-04 offline dump; the official update backup (V031/V036) only has encrypted `enc_libExSLNavi.so`. The car's decrypted copy would show how lane fields (`dir`, `idx`, `valid`) become the 81-byte 0xF1 frame. Locate with toolbox `ls` (no `find`), `adb pull`, no writes.
- [ ] Guard test: no new `hmgapi/mods` class may extend/implement a `hmgapi/hook` type
  other than `MethodHook` (dexdump check in the module test).

- [ ] **CarPlay → Android Auto switch (on car).** With a registered iPhone in wireless CarPlay
  and an Android phone paired, choose Android Auto in Phone Projection / Device Connections. Check
  logcat `HMG-Seogaemo-Wireless` for `Phone Projection connect type=2 transfer=1: stopping`, DiPO's
  `setDipoStatus() mDiPOStatus : 0` and CarPlay closing, then GPM `[HU >> MD] Sent STATUS_SUCCESS`
  rather than `STATUS_PROJECTION_ALREADY_STARTED`. Also confirm that the iPhone stays off while
  Android Auto runs and that choosing CarPlay again reconnects it. After the next drive, the iPhone
  should connect by itself. Check whether Phone Projection sends `connectPP` type 2 automatically
  when the Android phone's Bluetooth connects, because that decides the two-phone behavior. See
  `wireless-carplay-and-aa.md` § Switching.

- [ ] **Verify song info on wireless CarPlay.** Play music from the iPhone over wireless CarPlay:
  title/artist/album (and art) should show in the cluster and media widget. Capture the dipo log
  (`apps/com.daudio.app.dipo/*.log` in the export) for `NowPlaying started ... (try N)` /
  `NowPlaying not started`, and logcat for DiPO `onMediaReceiveTitle`. If started but nothing shows, the
  gap is DiPO/UI side; capture logcat around track change. See `wireless-carplay-and-aa.md` "Song info".

## 1b. Core hook host and installable modules

- [ ] **Finish the on-car check of the core hook host** (`core/hook/`, contract "Core hook host").
  Car-verified: one hook module alone (`hook-sample`, 2026-11-05: Settings logged
  `[hook-sample] hello from com.android.settings`; revert + restart left stock `app_process`, md5
  `33f79811…`, 9492 B, 0:2000, no extras, no wrapper lines in `dmesg`), and wireless CarPlay on the
  host including the migration from its old self-installed wrapper; turning CarPlay off on the host
  (2026-11-07: stock `app_process` MD5, files removed, `featurexml.cfg` lines and
  `persist.ium.support=carplay` restored; empty asset dirs were left, since pruned in `dfea62c`).
  Still open: Settings → Restore stock state releasing the host, and the boot guard (3 forced zygote
  crashes turn hooks off). Check after each: restart, `app_process` md5 `33f79811…`, no `dmesg | grep hmg-seogaemo-hook` lines,
  `/data/nemesis/backup/hmg-seogaemo/core/hook/status` gone.
- [ ] **Two hook modules on one wrapper (on car).** CarPlay is a hook module, so `hook-sample` next
  to it covers this: both load, and turning either off keeps the other. Procedure: adb ready;
  `make package`, `python3 tools/hsm pack out/hook-sample/module --out out/hook-sample`,
  `python3 tools/hsm push out/hook-sample/hook-sample-0.1.0.hsm`, `hmg-seogaemo-root hook-sample apply`,
  restart; check `logcat -s HMG-Seogaemo-Hook` ("hello from" in Settings and DiPO, CarPlay still
  connects), `/data/nemesis/backup/hmg-seogaemo/core/hook/status`, module status `info.hook_*`.
- [ ] Settings changed while on are applied by revert+apply; the zygote reads them only at
  start (restart needed). Decide whether hook modules should say so in the UI.
- [ ] After the last hook module is off, `sg_core_hook_release` removes only `core/hook/dex`,
  `core/hook/status` and empty `core/hook/mods/<id>`: `core/hook/core-hook.properties`, the empty
  `core/hook/mods/` and `modules/core-hook/{module.log,assets-repaired-boot}` remain; clean up.
- [ ] Status of an installed module that is off or pending restart prints `info.desired=off` twice
  (`core/hsm-module.sh` `hm_status`, then the dispatcher in `bin/hmg-seogaemo-root`); print it once.
- [ ] `tools/hsm pack` without `--out` writes to `./dist/` (not gitignored); default to `out/`.
- [ ] **Phone Projection menu on Korea (on car).** With wireless CarPlay/AA on, Settings > Phone Projection
  should open Device Connections (Android tab, split-view settings), not the wireless page
  (`wireless-carplay-and-aa.md`, "Phone Projection menu"). Check logcat `HMG-Seogaemo-Wireless` for
  `Phone Projection: stock Korean settings screen (region 0)` (confirms `Car.region()` is 0 in `com.android.btsettings`),
  that the entry still behaves while a projection runs (stock popup, no crash), that choosing Android Auto there switches
  from CarPlay, and that module off restores the wireless page.

## 1c. CarPlay connection owner (stage 3: publish only)

Background: [carplay-connection-owner.md](carplay-connection-owner.md) ("Verification" and "Item 9 design"),
[wireless-carplay-and-aa.md](wireless-carplay-and-aa.md) "CarPlay connection owner". Off-car tests pass; nothing ran on a car.
Turn it off with `setprop persist.hmg_seogaemo.owner 0` (restart DiPO's process or the head unit) for the baseline run.

- [ ] One iPhone, fresh boot: `owner: status 1` then `owner: status 3`, once each; Phone Projection lists the phone as connected
  with its name (PP log `requestWLDeviceConnectStatusUpdate ... connectStatus (3) transferType = 1`). A USB CarPlay phone creates no
  row and no status.
- [ ] Unplug or disable the phone: `status 4` only after DiPO is inactive; Phone Projection clears its current device. Start, stop,
  start inside 5 s: one `4`, then one `3`.
- [ ] Delete the Phone Projection row while disconnected, then reconnect: it is added again.
- [ ] Phone Projection's own reaction to 3 and 4: no unexpected popup, no auto-connect of another phone after the end, Android Auto
  still starts. Record any PP log line that changes.
- [ ] Delete the connected phone in Bluetooth settings: expect the stale state until stage 4 (`ProjectionDelete`); note what remains.
- [ ] Kill switch `0`: behaviour identical to 0.1.47-beta.2; logs show `owner: off`.
- [ ] Known gap to confirm: the `device_list` row survives the module's removal (owner decision in the design note).
- [ ] **Delete the connected phone in the Bluetooth list (stage 4, `ProjectionDelete`).** Expect the order in logcat:
  `delete: deletion ... held: disconnect sent`, then the session's finalize, then `status 4`, then
  `deferred database deletion (matching end) completed`. Afterwards the row is gone from Phone Projection and CarPlay does not
  reconnect by itself. Note the 15 s fallback line if the end did not come.
- [ ] Delete a phone that is not connected: stock path (no `delete: deletion ... held` line), immediate row removal.
- [ ] Delete the connected phone with USB CarPlay (wired) connected: stock path.
- [ ] Delete a second, not connected phone while the first is in wireless CarPlay: first phone untouched.
- [ ] Re-pair right after a delete: a connect cancels the deletion (`connected again after its end`); the row is kept.
- [ ] Kill switch `0`: no `delete:` lines, stock delete behaviour.
- [ ] **Two iPhones (stage 5, item 11a; needs two phones and the owner on).** Expect no change when B joins Bluetooth while A runs
  (`kept <mask>` line naming A, B's SPP remembered only). Ending A while A is still eligible re-attaches A and leaves B up but
  unattached. Ending A while A is not eligible (move A out of range or turn its Bluetooth off first) attaches B.
- [ ] Disconnect B in Phone Projection while A runs: `ignored`, A keeps its session, nothing held. Disconnect A: A stops and is held;
  B starts only after A's end and only if B's SPP is up and not held.
- [ ] Cancel a connecting phone in Phone Projection: `connection of <mask> cancelled: held off`; its attach never runs.
- [ ] Unpair A while it is connected: `bond removed` line, session stopped, A not attached until paired again; re-pair: `paired again`.
- [ ] A user-disconnected phone (held) stays off until its Bluetooth link drops and it connects again, not for a timer.
- [ ] Kill switch `0` with two phones: arbitration off, behaviour as 0.1.47-beta.2 (no `kept`, `ignored` or `bond` lines).

## 1d. Korean cars beyond the Ioniq 5 (beta 0.1.49-beta.4, nothing verified on a car)

Background: AGENTS.md "Known gaps", `car-mapping.md`, `wifi.md`, `wireless-carplay-and-aa.md`. Upstream references (gitignored, clone into `tmp/`): StopDragon/korea-projection (NEMESIS package, 13 confirmed Korean cars), its fork StopDragon/HMG-API branch `korea-build`, Open-HMG/HMG-API issues 21, 22, 108.

- [ ] **Verify the widened gates on the Ioniq 5 first.** `cars=*.KOR.*` on all modules, offered car mapping
  (must not pop up on the bundled NEEV map), the car-check `firmware`/`onebin` lines, unchanged apply/revert of
  `wireless-carplay-and-aa`. Then try another Korean car and export the map via the issue form.
- [ ] **Per-car data for wireless CarPlay on other cars.** `owns_lines` lists 22 `<code>_kr` onebins by naming guess
  (`neev_kr`, `depehev_kr` verified, rest not); the `app_process` stock MD5 is the Ioniq 5 value, so other cars
  end in a conflict until their MD5 is added. Collect both from Car Reports. Native recipes were not checked per car.
- [ ] **Hotspot start where the stock call is a no-op.** Niro (Open-HMG/HMG-API 21) logs
  `setWifiApEnabledForConnectivity` then nothing; korea-projection starts the stock `hostapd` + `dnsmasq` itself
  (5 GHz channel 149, locks `wpa_supplicant.conf` to stop a 30 s Wi-Fi service restart loop). Needs a new API
  function and ownership design; not started.
- [ ] **Wi-Fi chip probe on a car.** Button `wifi_probe` in the wifi module (`sg_wifi_probe`): unverified, in
  particular that Wi-Fi/Bluetooth recover after the switch goes back, and that it is only reachable while the
  module is on. Decide whether it should also be offered before the module is enabled.
- [ ] **Connectivity SSID/PSK sync (`Bridge.syncConnectivity`) on the Ioniq 5.** Check the logged
  `connectivity SSID and password set` line; if the pair already matched on this car nothing changed.
- [ ] **Partial maneuver updates keep the exit angle.** Check on a drive (Apple Maps and NAVER) that
  distance-only updates keep the arrow and that a new maneuver at the same index does not inherit the old angle.
- [ ] **"Reading USB" toast on wireless connect.** K5 PR (Open-HMG/HMG-API 108) hooks
  `com.daudio.app.dipo.k.d.lo()` by name with a fixed resource id. Not done: find the NEEV class/method and the
  `msg_reading_usb` resource in our dump, then add a proper hook point.
- [ ] **Updated upstream references.** HMG-API moved to Open-HMG with the wireless mod in
  Open-HMG/hmgapi-wireless-carplay-aa and 106 commits after `4fab437`; `UPSTREAM.md` and `tools/upstream-diff.sh`
  still use the old repo and baseline. New hook points there (`dipo.carplay.disable_bluetooth`, `decode_failure`,
  `screen_timeout`, `force_key_frame`, `framework.hscan_service.battery_12v_*`) are not in our catalogue.
## 1e. wired-adb

Background: [wired-adb.md](wired-adb.md).

- [ ] **First on-car run (CN7 KOR 260902 is the verified base).** Module on, status asks for a key; import
  `HSM/adbkey.pub` from a USB drive; plug the Mac in; `adb connect 192.168.2.249:5556` (Internet Sharing on) and the
  `fe80::c7ad:b%<iface>` form; `adb shell id` shows uid 2000 with the adb groups; a computer whose key was not imported
  stays unauthorized; `adb root`/`tcpip`/`usb` are refused; file push/pull round trip; replug and head-unit restart
  reconnect; module off stops `cable-link` and removes `sgncm0`; stock adbd state, `persist.*` ADB properties and the
  wireless projection are unchanged throughout. Check `daemon.cable-link.log` and `logcat` for the privilege drop.
- [ ] Other units: which USB port carries the Mac (the scan takes any), whether `/dev/net/tun` exists and is usable
  by root, tcc803x behaviour.
- [ ] A Mac-side helper that reconnects automatically (the standalone package had a LaunchAgent bound to one Mac's
  interface names); for now the owner runs `adb connect` by hand.

## 2. Older open items

- [ ] **Wireless CarPlay call state on the car** (`wireless-carplay-and-aa.md`, "Wireless CarPlay
  call state"). After connecting, the module log shows `CarPlay call state: call state started, call
  updates started`; logcat shows DiPO's `analyze CallState` and a non-empty caller list while ringing.
  `map verify` passes the optional `dipo.carplay.telephony`. Then, parked: CALL short/long press idle
  opens CarPlay's Phone app (log `CarPlay CALL key: HookSwitch released ... opening the Phone app`), while ringing (answer) and in a
  call (hang up); call OSD and split screen; no duplicate or stuck call screens after the call ends.
  Evidence before the change: `tmp/car-sessions/2026-11-10-carplay-call-button/`.

- [ ] **First car other than the Ioniq 5 KOR.** Candidates with bundled host maps: Avante CN7 KOR
  `260902` and Avante N CN7N KOR `260319` (`maps/hyundai/cn7*/`, 2026-11-09, no on-car reflection).
  Install (`os=any`), check that `map status` accepts the bundle and `map verify` passes reflection,
  that modules move from `incompatible` to usable, `@onebin@` resolves the right `featurexml.cfg`
  (CN7N has the three wireless lines, CN7 has none), and revert restores it. CN7N still needs its stock
  `app_process` MD5 as a product-scoped `stock_file.N` for CarPlay (CN7 has it; runtime contract, "Car gate").
- [ ] `HmgSeogaemoMapTool.run` derives the export layout only for `NEEV` (`maps/hyundai/ioniq5/...`);
  every other product exports as `maps/unknown/<prefix>/<region>/<firmware>`. Teach it the bundled
  makes/models (CN7 → `hyundai/cn7`, CN7N → `hyundai/cn7n`) or derive the make from the bundle.
- [ ] `nemesis root -c` with long commands fails with "daemon write failed"; find the
  limit and keep app/root commands below it (split or script file).
- [ ] Restore stock stops at the first module conflict and leaves later modules
  not attempted; decide whether to continue with the others (`stock-restore.md`).
- [ ] Show "/system stays rw until restart" (remount-ro EBUSY) in the UI/status, not
  only in `module.log`.
- [ ] (With the UI/UX redesign) Wireless ADB shows "확인 불가" / `adbd 상태: stopped`
  when the app polls during the boot re-apply's adbd restart (about 70 s after boot):
  `wireless-adb.sh` status reports `failed` while `init.svc.adbd` is not `running`, and
  the app never re-polls. Report a transient "applying" state and re-poll in the app.
- [ ] (With the UI/UX redesign) Switching Wi-Fi (built-in client) -> CarPlay from the CarPlay row
  refuses with "ADB state unknown" until the Wireless ADB screen has been opened once.
  The plan/precheck uses a stale or unknown wireless-adb status instead of polling it;
  refresh dependents before planning.
- [ ] On-car checks not yet done: wifi-client -> wifi takeover after a USB and an OTA update; USB adapter roles (driver load, client, hotspot); wifi built-in client disable exact restore (+restart);
  both user buttons after restart and after visiting stock settings
  (`user-button-shortcut.md`); full NEMESIS uninstall leaves the unit byte-identical
  (`stock-restore.md`); QuickBoot/ignition-only cycle behaviour (`boot-lifecycle.md`).
- [ ] On-car check: Car tab cleanup of `hmgapi-wifi` when `/system/build.prop` holds the
  `persist.wifi.state=3` line (runtime contract, "Other packages"). Tested off-car only, also on
  the bytes of a CN7 KOR `260902` car's file; on that car the line was removed by hand
  (2026-11-14). Check the rewritten file (bytes, mode, owner), the cleared property, the ledger
  rows and a normal restart.

## 3. Planned features (owner-approved direction)

Evidence and candidate hooks: `neev-kor-api-inventory.md`.

- [ ] Vehicle firmware OTA blocking.
- [ ] CarPlay per-component switches (audio, TBT, Siri, …).
- [ ] USB ADB role switch.
- [ ] Battery diagnostics, read-only first; any control needs owner approval.
- [ ] EV information to the phone over iAP2 (EV routing).
- [ ] Virtual exhaust / driving sound in the cabin: research the head-unit audio path and the
  vehicle-speed/accelerator signals available to it (and any stock sound feature to reuse).
- [ ] Manual battery preconditioning (start battery conditioning without a navigation
  destination to a charger); find the BMS/thermal request the stock EV navigation sends.

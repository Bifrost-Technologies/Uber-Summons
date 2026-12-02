# Uber Summons — development must read

Updated 2026-11-21. This is an engineering handoff, not proof of native acceptance.

## Purpose and ownership

Public rider/provider coordination through native addon messages, prefix UBERSUM1. Uber.lua owns dispatch/queues; Orders, Drivers, Presence, Billing, Reservations and Delivery own their named states; RealmScope validates native realm/faction freshness; Roster/Interface/ServiceUI render; Notifications/ServicePreferences are preferences; PhaseKeepers is separate peer evidence; PeerDiscovery is loaded LAST and wraps older Send/Receive behavior.

## P2P and authority contracts

- Rider and selected online provider communicate directly. Background operation must not require the founder online or whisper offline cached founder/provider names.
- PeerReachable uses recent authenticated addon traffic (75s), native online guild/friend/group evidence. The peer cache is bounded (200 entries; old observations expire). Preserve gates on all background packet families, not just HELLO.
- Native GUILD/PARTY/RAID discovery may elicit direct replies. Do not assume unsupported custom addon CHANNEL transport. Explicit manual provider probes are distinct from silent recurring probes.
- Booking needs matching fresh realm/faction scope (90s). An offline scheduled reservation can use matching cached authenticated scope, but actual delivery still requires a fresh bookable provider. Never interpret unknown realm/faction as matching.
- Founder-approved roster/policy authority must come from the authenticated native sender. A peer relaying a founder-looking payload is not founder authority. Cached approvals let known clients work founder-offline; brand-new clients still need an authentic roster for newly approved drivers.
- Public IsDispatcher is false. Creator provider approvals, pricing/moderation/admin UI belong in a separate PRIVATE companion. Public files named Administration/AdminUI/NetworkStats are not permission to reinsert those methods. Public ZIP checks reject creator management methods.
- Recruitment applications use a native mailbox draft; the player clicks Send. Opening a draft is not mail delivery. Existing mail must be inspected before acting on it. Do not reintroduce automated offline applicant whispers.
- Validate/repair malformed UberDB root and bounded providers/orders/inbox/outbox/drivers/applications/policies/audit/reservations. Preserve request identity, duplicate prevention, ownership and evidence for billing/delivery.

## Validation and limitations

Use uber, uber-services, uber-notifications, uber-public-private and public-runtime-regressions in the integration workspace. Load full manifests for public/private boundary tests, not a convenient subset. Native acceptance remains required with two independent clients, founder logged out, offline reservations, mailbox application, native identity authorization and real travel evidence. A simulation or local receipt is not a completed summon or payment.

## Manifest snapshot (2026-11-21)

Primary: Uber.toc; compare Uber_Camelot.toc. Header values and file lists below are a source snapshot; the current TOC wins after a later change.

```text
## Interface: 16001
## Version: 0.5.0-beta.13
## SavedVariables: UberDB, SummonClickHelpersDB
```

Runtime load order:

- Uber.lua
- Orders.lua
- Drivers.lua
- Presence.lua
- Billing.lua
- Administration.lua
- Reservations.lua
- Delivery.lua
- Interface.lua
- Roster.lua
- ServiceUI.lua
- AdminUI.lua
- NetworkStats.lua
- Notifications.lua
- RealmScope.lua
- SummonHelpers.lua
- PhaseKeepers.lua
- ServicePreferences.lua
- PeerDiscovery.lua

## Development rules

Read this guide and the TOC before editing. Treat declared load order, saved-data structure, public/private boundaries and native API restrictions as contracts. Preserve explicit user settings; validate malformed saved data without wiping unrelated history. Never decode secret values or treat unavailable data as success. Do not register restricted raw combat-log events through pcall. Ordinary dashboards must remain closeable in combat; protected descendants stay in separate windows.

An input send, announcement, queued request or local receipt is not proof of native delivery, acceptance or completion. State claims must match their evidence. Bound peer caches, incoming payloads, work queues and retry loops; retain cancellation/request identity for asynchronous work. Add a regression check for a real failure, not a test that merely repeats the implementation.

Source changes are local until explicitly approved for GitHub/CurseForge publication. Keep install ZIPs manifest-driven, verify contents/CRC/hash and compare both client TOCs. Never package private companions or the whole checkout into a public release. Native gameplay and independent-client validation remain separate from offline simulations.

When learning a failure or changing behavior, update this guide with environment, symptom, evidence, fix, affected symbols/tests and remaining validation. User instructions supersede historical design notes.


## Send-failure burst follow-up

0.5.0-beta.14: old Tick used a partial packet suppression list, so background S/H3/SCOPE1/CAP7 replies could each print a generic failure. Peers could go offline between enqueue and dispatch. The screenshot alone does not prove an incoming ride or malicious sender. Centralize background classification, recheck dispatch reachability, back off the failed endpoint for 30 seconds and prune only its queued background packets. Keep critical request/receipt traffic intact; actionable failures are limited to one chat warning per 30 seconds. /uber network exposes 50 bounded in-memory metadata records (five displayed), native result enum and native sender/query provenance, never full payloads. Tests: uber-transport plus existing Uber suites. Native multiplayer/send-result acceptance remains pending. Do not remove authority checks or quiet real ride failures as a spam fix.


## Realm/faction directory and protocol review — 0.5.0-beta.15

Protocol.lua now loads LAST, after PeerDiscovery.lua, to validate packets before legacy wrappers mutate caches. Both client TOCs must retain this order. The boundary rejects unsupported channels/types, control characters, payloads over 240 bytes, invalid field counts, contradictory presence and nonfinite status fields. It retains legacy KEEP1 and SCOPE1 compatibility. Receive traffic is bounded per native sender (20/second, 120/10 seconds; 200 tracked senders with 120-second expiry). Rejections retain metadata only and never reply to malformed traffic. /uber network reports rejection counts; rejection does not prove malicious intent.

SCOPE2 adds native realm ID/region and sender timestamp to realm/faction announcements. Approved native senders must match their explicit realm suffix; stale/replayed versioned scopes and downgrade attempts are rejected. Fresh matching scope is required for immediate booking; cached matching scope can support offline reservations. Unknown faction is never inferred as matching. Pricing profiles and filter preferences are separated by realm/faction/IDs and native character. Existing same-character legacy price profiles are imported without deleting history.

The directory defaults to My realm + faction; its button toggles All known networks. All includes known/cached providers, including unknown scope, for browsing; it does not authorize incompatible bookings or provide a global registry. PvP, PvE and RP realm names use the same native identity checks; there is no realm-type exclusion. Native WoW transport still determines cross-realm/faction discovery and communication. Opposite-faction requests lacking authenticated scope cannot have faction invented from packet text. No cross-faction/cross-realm summon capability is claimed.

Regression coverage: uber-protocol exercises 42 faction/realm/replay/channel/flood cases; uber-public-private loads the final protocol and models the production four-packet/second dispatch cadence for paged-roster tests. The tracking panel tolerates missing ETA in incomplete cached orders. Full affected suites and native multiplayer acceptance are recorded separately; offline passes do not establish gameplay delivery.


## Blue theme — 0.5.0-beta.16
Navy window backgrounds, blue cards/borders, azure headings and online-provider accents replace the teal styling. Keep warning, connection and notification colors semantic. This is a visual-only change; protocol, booking rules and saved settings remain unchanged. Verify rendering in game after /reload; offline UI tests do not establish visual acceptance.

## Stable version preparation — 0.5.0
Both TOCs now declare 0.5.0. Stable publication requires tag v0.5.0: scripts/release.py marks untagged branch uploads alpha, beta-tagged versions beta, and plain version tags release. The workflow likewise marks branch GitHub downloads prerelease. Keep branch artifacts nonstable; renaming a local TOC does not publish or promote any remote file. Uber has no in-game available-version notifier. Addon-manager matching, release channel, compatible game version and moderation can affect available updates; the specific owner's manager issue remains unconfirmed. GitHub/tag/CurseForge publication still requires explicit owner approval. Native gameplay acceptance remains as documented above.

## Stable push releases — 2026-11-22 (supersedes tag-only guidance)

Owner requests stable public releases on default-branch pushes. Plain X.Y.Z TOC versions now produce CurseForge release and GitHub non-prerelease/latest downloads on default-branch pushes as well as matching version tags. Explicit beta/alpha versions retain their prerelease channels. Feature branches only build artifacts; existing publication gates remain. Branch ZIP/tag labels retain commit hashes to distinguish pushes. Increment the TOC version for subsequent user-facing updates. Both client TOCs must match. Local edits do not publish/promote old remote files; no push/upload was performed. Moderation, compatible game-version metadata and addon-manager matching still affect update availability. Stable channel classification is not proof that pending native acceptance checks passed.

## Ruleset/faction directory, filter dropdown & UI fixes
Added WoW Forever ruleset detection (`U:NormalizeRuleset`, `U:LocalRuleset`) supporting `Normal`, `PvP`, `RP`, and `RPPvP`, updated `U:ScopeMatches` / `U:ScopeRealmAllowed` / `U:DriverScope` / `Presence.lua` / `PeerDiscovery.lua` so drivers match by Ruleset + Faction, added `U:FormatDriverScope` display on `Drivers` rows (`Uber/Roster.lua`), replaced the `Drivers` scope toggle with a checkmark dropdown menu (`U:DriverFilters`, `U:SetDriverFilter`, `UberFilterMenu`) filtering by `Available to me`, `Online only` (both enabled by default), `Warlocks (Summons)`, and `Mages (Portals)` with online-first sorting and empty-filter messaging, raised/bordered popup windows with drag support (`PhaseKeepers.lua`, `SummonHelpers.lua`, `NetworkStats.lua`, `Notifications.lua`, `ServiceUI.lua`, `Roster.lua`), and repositioned `rememberServiceCheck` clear of ETA controls in `Uber/ServicePreferences.lua`.

## Uber-only private summon log — 2026-11-27, 0.5.1

Owner moved summon order history out of the guild addon/toolkit into Uber and requested the Uber ticket be shown when the customer is summoned. SummonLog.lua loads before PeerDiscovery.lua; Protocol.lua remains LAST. Both client TOCs add SavedVariablesPerCharacter: UberSummonLogDB. This local character ledger is distinct from UberDB billing, network evidence, provider authority and peer state. No creator/admin features, casting automation or new network packet families are introduced.

/uber log, /ubersummonlog or Private summon log on Uber's main window opens an ordinary movable X/Escape-closeable window. It lists native ritual attempts, local ritual-success times, separately corroborated arrival times and private trade receipts on ten-record pages. Retains all owner-requested history without automatic pruning; storage grows with records. Runtime cast correlation caps at 32, pending evidence 64, public status queue 20. Incoming local native events are processed independently of the main window/service UI. No restricted combat log subscription or global error suppression.

Player spell 698/7720 SENT supplies native recipient/cast GUID. A unique current inbox request matching recipient and active camp supplies its actual request ID as Uber ticket. Unknown/unmatched/ambiguous or non-service casts are walk-ups, not fabricated bookings. Duplicate cast success is ignored. Party/raid sees only the current ticket (or labelled walk-up ID), recipient and ritual cast; arrival unconfirmed. Requested/failed casts do not announce a completed summon. Status text is capped at 240 bytes and paced two seconds; changed native group membership/type cancels stale queued messages. Chat can be disabled inside the log. No timestamp/history/payment details are broadcast.

The existing Delivery Evidence function is observed only after its normal authority pipeline. SUMMON_CAST's native cast GUID links the private row to its evidence ID. DELIVERY_CORROBORATED/PARTY_TRAVEL_CORROBORATED references are consumed after the caller populates cast/arrival fields. Recipient and camp must match before the private record gets Arrival corroborated by customer report and a current-ticket arrival update. No protocol Receive wrapper, validation bypass or synthetic delivered flag. Corroborated client evidence remains distinct from server-certified proof.

Trade receipts require both native accept flags, readable copper, unchanged trade terms and native ERR_TRADE_COMPLETE. Close/cancel alone never confirms money. Duplicate completion events cannot duplicate a receipt; a five-second post-close window handles event order. Incoming/outgoing amounts and completion time stay in the private ledger. A unique recent matching recipient (including native GUID when exposed) within fifteen minutes gets a clearly inferred order link. Missing/ambiguous matches stay unassigned. Existing DRIVER quote recipient-confirmed mail receipt amounts are copied during native inbox inspection and retained after quote cleanup, labelled Ticket mail receipt (quote/ticket level, not additional per-cast payments). Local trade recording never changes quote.receipts, paid flags, delivery status, split pricing or mail ownership.

Legacy TranquilitySummonLedgerDB remains passively declared in the guild Summons TOC only to preserve saved data. On PLAYER_LOGIN after addons have loaded, Uber imports its historical orders/attempt times and receipts idempotently, preserving original data and marking them Legacy (no Uber ticket). Existing legacy IDs are mapped to new local log IDs for receipt links. The guild runtime Orders.lua, ledger button and slash route are removed; Titans toolkit was not changed. If the old saved data is not loaded (old addon disabled/absent), no migration is fabricated; the original SavedVariables file remains untouched.

Validation: uber-summon-log tests true tickets, native ritual duplicate handling, cast-vs-arrival wording, existing validated arrival evidence, private UI, confirmed/duplicate trade receipts, billing isolation, preserved mail amount, unmatched walk-ups, failed casts, group change cancellation and idempotent legacy migration/removal. Existing Uber, services, notifications, public/private, transport/protocol, guild and combat-dashboard suites pass separately. Native independent-client summon offers/travel, actual ticket chat, trade event ordering and UI/performance remain pending. No remote publication authorized.

Observed local install 2026-11-27: Uber 0.5.1, 28 runtime/asset files hash-verified in the owner's AddOns/Uber folder. Backup: D:/World of Warcraft/_forever_/AddonBackups/uber-test-20261127-111631. Guild 1.0.8 removal installed separately; old Orders.lua absent, no Titans ledger integration present. SavedVariables untouched. Ten targeted offline suites passed (uber-summon-log, uber, uber-services, uber-notifications, uber-public-private, uber-transport, uber-protocol, public-runtime-regressions, guild, dashboard-combat). Native ticket chat, migration, summon/trade and arrival acceptance still pending. Receipt: owner-workspace dist/UBER-TEST-INSTALL-RECEIPT.json. No public push/release/upload.

## Unknown recipient chat fix — 0.5.2, 2026-11-27

Observed owner screenshot shows [Uber walk-up #2] Unknown recipient - ritual cast; arrival unconfirmed in raid chat. This was our status announcement, not a native unknown-player error. Confirmed code cause: START/SUCCEEDED without matching readable SENT data created an Unknown recipient row and Announce did not require identity. New rows explicitly record recipientKnown; Announce rejects unidentified recipients for both ritual and arrival statuses. The private attempt/time remains in history. Matching Uber serviceCastTarget native SENT evidence may resolve only the identical cast GUID. Late SENT can identify an existing unknown row. Never substitute the current target, previous cast target or another group member. Unknown/secret data remains private/unknown.

uber-summon-log now covers missing SENT success, stale other-cast target, silent unknown arrival, exact-cast native fallback and late SENT. Native payload omission/callback ordering is not established from the screenshot; those are possible triggers rather than a proven client cause. In-game verification remains pending. Both TOCs use 0.5.2; no remote publication.

## Recover recipient and keep announcements — 0.5.3

Owner clarified that announcements must remain: resolve the recipient rather than treating silence as the fix. SummonLog now also samples the native UnitSpellTargetName(player) during ritual START/CHANNEL_START, gated on the active native casting/channel spell ID. A casting GUID mismatch is rejected when exposed. This captures the actual spell target (including focus/mouseover casts), not the currently selected target. It is cached on that cast record before completion. Public SENT and same-GUID serviceCastTarget evidence remain valid paths. An existing unknown row can be resolved by this native active-cast evidence or late SENT, matched to its Uber ticket, and announced normally. If native SENT identifies it only after success, the named ritual announcement queues once rather than staying suppressed.

Secret/unavailable spell target data is never decoded or substituted with current-target guesses. The exact reason the owner's client omitted the original recipient is not proven by the screenshot; native payload/timing support still requires gameplay verification. Regression exercises empty SENT -> casting target, target selection changing after capture, channel target, restricted target and late-after-success exactly-once named announcements. Announcements remain enabled by the existing saved chat switch; privacy/payment/protocol rules unchanged. TOCs 0.5.3.

## Summon/payment status without amounts — 0.5.4

Owner explicitly requested summon and payment confirmation in chat without disclosing the amount. Validated native/customer-travel evidence now says summon confirmed (arrival reported); ritual success alone still says arrival unconfirmed. A completed, positively incoming trade with a unique recent recipient/order link can say payment received (trade confirmed). A newly increased DRIVER quote recipient-confirmed mail receipt can say payment received (mail confirmed) after native inbox inspection. Trade-close, cancelled/changed trades, sent-mail notices, unmatched/ambiguous receipts and outgoing-only money do not trigger payment confirmation. Payment acknowledgement means a receipt, not paid-in-full or authorization to alter billing/delivery. Trade-to-order purpose remains explicitly inferred in private records.

Only ticket/name/status/receipt source enter public chat, never copper, gold, prices, totals, balances, tips or history. The recipient must still be in the current native party/raid. Confirmation is deduplicated persistently per recipient/ticket (or local walk-up ID), so repeated trade/system/mail events and quote rows do not spam. Existing group-snapshot cancellation, chat switch, pacing, privacy and payment authority remain. Added regressions verify actual arrival wording, trade/mail-only confirmation, amount redaction and duplicate suppression. Native gameplay/chat/trade acceptance remains pending. TOCs 0.5.4; no remote publication.

## Uber-owned summon control and announcement diagnosis — 0.5.5

Owner reports no announcements and requires this feature only in Uber. Read-only SavedVariables metadata showed chat was not off, thirteen unidentified recent entries and no identified entries; no customer names or money were printed. This confirms recipient lookup was the active saved-data blocker, not proof of the specific native API failure.

/uber summon or Summon rider in the private log opens Uber's own group-rider selector and native physical Ritual of Summoning button. No dependency on Tranquility or Titans controls. The clicked button binds a selected native group unit and captures its public roster name/GUID. The next matching spell-698 native event within three seconds binds that intent to its cast GUID, revalidating current unit identity, then supplies the same-cast service target to Uber's normal delivery path. Native SENT/active-spell target remains authoritative when present. Recycled group slots cannot silently change the chosen rider. No current-target guessing, no auto cast or client-input helper.

Secure creation is deferred out of combat; warlock class and learned ritual are required. The secure button is independently parented/positioned under UIParent, never a protected child of the ordinary selector/log/dashboard. Native state driver hides it in combat, and closing the ordinary selector clears intent and hides/unregisters the secure control outside combat or defers cleanup until combat ends. Each cast requires the player's physical button click; helpers/reagents/mana and native validation remain required. No unrelated addon is modified to report targets. Native casts made outside Uber still depend on the target data the client actually exposes.

The old group fingerprint required every raid GUID and could block all announcements for an inaccessible/distant member. Context now uses public native roster names (including raid-roster fallback), then GUID if needed; unidentifiable slots use roster revision to cancel stale queues. With complete native names, unrelated roster-update events do not invalidate queued chat. Actual membership/type changes remain guarded. Private log footer now reports the last announcement gate/queue/send-attempt state instead of silently swallowing every failure; no public diagnostic spam.

Regressions add an Uber secure-click cast with empty native target APIs, correct named announcement, UIParent secure isolation, group-slot identity changes, close cleanup and distant raid GUID handling. Other Uber protocol/services/public-private checks pass. Native secure clicks, actual spell-event timing, combat X/Escape cleanup and real chat delivery still require gameplay verification. No server-certified delivery claim or payment authority change. Version 0.5.5, local testing only.

## Selected-target spell workflow — 0.5.6, 2026-11-28

Owner explicitly requested ordinary Ritual of Summoning casting with the selected party member supplying the recipient, without using Uber's summon panel. This supersedes the earlier no-selected-target fallback policy for spell 698. At native SENT/START/CHANNEL_START, when the spell event has no target and the cast has no identified recipient, capture the selected target only if it matches a current native party/raid member by UnitIsUnit, readable GUID or public qualified name. Native group roster supplies the retained name. No selection is sampled at SUCCEEDED; switching targets after initiation cannot change the captured recipient. A non-group/unknown target is never substituted. Explicit native SENT target remains authoritative when supplied.

The selected recipient is bound to that cast GUID and Uber's same-cast service target, enabling ordinary named ticket/ritual updates and existing arrival/payment evidence without a new window. The optional summon selector remains available but is not required. No secure casting UI is opened or created by normal spell events, no input/casting automation is introduced, and log/payment data remains Uber-only/private. The owner-reported window stacking makes the separate-selector workflow undesirable; this change removes that workflow requirement rather than claiming a generic fix to every addon's frame layering.

Regression now covers empty SENT with selected raid member, changing target before completion, non-group selection rejection, and CHANNEL_START identity when SENT/GUID APIs are unavailable. Native callback timing and game-client confirmation still need gameplay verification. Core protocol/payment authority unchanged; both Uber TOCs 0.5.6.

## Automatic cast-start / accepted-or-nearby success — 0.5.6

Owner further requested fully automatic chat on ordinary casting: announce summoning the selected member at native START/CHANNEL_START, then summon successful when they accept or become nearby. Named start announcements are deduplicated across channel/start/end; instant/no-start clients fall back to success or late identification. Native ritual completion alone never becomes delivery success. No panel needs to be opened.

At recipient capture, snapshot native proximity and C_IncomingSummon.IncomingSummonStatus when available. For up to 180 seconds after successful ritual casting, check only the newest unresolved cast for each still-matching native group member. Native status transitioning from a known non-Accepted baseline to Accepted produces summon successful (accepted), recording acceptedAt separately from arrivedAt. Public UnitPosition distance within 40 yards (same instance), checked UnitInRange, or native interaction range can establish a not-nearby -> nearby transition and produce summon successful (nearby arrival observed). Someone already nearby at initiation does not generate a new-arrival success. Unknown/secret range/status is not converted into success. With an unknown initial range, an actually observed far -> near sequence is required.

Nearby success is an owner-requested attribution heuristic: walking/teleporting nearby can also satisfy it. The private log labels the evidence rather than treating it as server proof. Existing Uber corroborated cast/customer-travel evidence still records arrival reported, but a per-row successHandled flag suppresses duplicate success announcements after acceptance/proximity. Native party acceptance does not independently identify the summoner; its timing/recipient correlation is recorded as native group status, not stronger billing/network delivery authority. No modification of Uber quote receipts, existing delivered flags, pricing or protocol acceptance. Native current-target capture is only at cast initiation, never substituted at completion.

The one-second completion watcher does no roster/proximity work with no unresolved successful casts. Cast count, age window, per-recipient selection, group-snapshot checks and existing chat pacing bound active work. Payment amounts/history remain private and payment receipt rules are unchanged. Tests add automatic start before completion, no end-message duplication, observed far-to-near success, no false already-nearby success, native accepted transition and no acceptance/nearby duplicate. In-game native range/acceptance availability, timing, attribution and chat delivery remain pending.

Selected-target precedence follows the owner's explicit normal-casting workflow: a verified selected group member at initiation wins over the native spell target (which may describe the ritual itself/caster). Once selected-target capture is bound, later START events do not overwrite it after a target switch. If selected identity first becomes readable at START after an earlier native-only row, update that same row and re-match its ticket rather than retaining another recipient's ticket. Native spell-target data remains fallback when no selected group member is available. Regression covers a ritual self-target payload with a different selected recipient.

## Private trade/payment confirmation — 0.5.7, 2026-11-28

Owner clarified that trade/payment recording stays private and its confirmation must be a private addon alert in the chat window. TradeNotice now uses only DEFAULT_CHAT_FRAME:AddMessage after confirmed native trade completion. It never calls SendChatMessage or queues party/raid/whisper/addon packets. The local alert says Trade confirmed with <name> and, only for positive incoming gold, Payment received. It omits amounts, balances and prices. Outgoing-only trades say Trade confirmed without claiming payment received. Per-receipt alert flags plus existing native completion deduplication prevent replay.

Recipient-confirmed driver mail can likewise produce a deduplicated local-only Payment received notice. Public summon start/success messages remain controlled by Order chat ON/OFF; private receipt confirmation is independent of that group-chat switch and does not require the payer to remain in the group. Private logs retain native trade amounts/time and inferred ticket links; no quote/billing/delivery authority changes. Cancelled, changed or merely closed trades still do not confirm payment. All earlier payment-in-party/raid instructions are superseded by this explicit owner clarification.

Regression now records separate native chat sends vs local AddMessage alerts, verifies completed/duplicate trades produce a single private alert, no payment enters group chat, mail rescan deduplication, and no amount appears in the local confirmation. Native game/trade event and UI verification remain pending. Both TOCs 0.5.7; local testing only.

## Announcement wording — 0.5.8, 2026-11-28

Owner requested plain Uber summon #X instead of Uber walk-up #X. The announcement and private-log display now use summon for locally numbered records without a booking ticket. Actual booking-ticket labels and internal IDs/deduplication keys are unchanged, preserving saved history, payment flags and existing ticket authority. Targeted uber-summon-log regression verifies the new announcement text. No behavioral/protocol change or native acceptance claim.


## Cyan controls and layout — 0.5.9, 2026-11-29

Owner screenshot confirms Private summon log overlaps Mailbox and the remember-service checkbox overlaps ETA. Interface.StyleButton replaces red template artwork with cyan normal/pressed/hover states and muted disabled states at creation for Uber-owned buttons, including the independent secure summon control. No recurring theme scan or global template modification. Header log occupies x454–662, Mailbox x674–870; subtitle ends at440. Remember-service moves to x570 after ETA input ends530. Footer starts214 beside Phase keepers (ends200). Existing content/tab bounds remain unchanged. Both TOCs 0.5.9. Native screenshot is pre-fix evidence; post-fix native visual/performance and combat acceptance remain pending. Uber remote reconciliation and publication gates from the release audit still apply.


## Open provider eligibility — 0.5.10, 2026-11-29

Owner replaces mandatory creator approval with level 30+ Warlock / level 50+ Mage eligibility. OpenProviders.lua loads after PeerDiscovery and before final Protocol. Approved is the compatibility eligibility predicate: local native class/level must meet thresholds; legacy approved/founder records do not bypass missing level evidence. Existing explicit BANNED/REMOVED policies remain enforced. Admin and billing authority do not follow from eligibility; managed rates and receipts remain unchanged.

PROVIDER1|class|level|timestamp enrolls only the authenticated native sender, not a named third party. Remote class/level is a sender claim, not server attestation. Final protocol still validates channel, byte/field bounds and receive budget before enrollment. Accept fresh (90s past / 10s future), integral bounded levels and supported classes only; reject older timestamps. Save at most 200 profiles for up to seven days for offline reservations; live booking still requires fresh native presence and matching realm/faction. Identity packets precede scope/presence/status per endpoint every 15 seconds at most, using existing dispatch/reachability/backoff; no global registry or cross-network capability is added. Older clients cannot discover unreviewed providers; providers and riders need the updated addon. Native multiplayer validation remains pending.

Automatic login availability continues the existing service preference; it now checks native eligibility instead of creator approval. UI directs eligible users to Driver desk without an application. Level/world events refresh controls; loss of eligibility closes availability on the next existing tick. Legacy application/history/policy records are preserved. No publication authorized or performed.

Validation for 0.5.10: all 45 integration-workspace regression suites pass, including 33 new full-runtime open-provider checks. Manifest audit compiles 131 Lua sources across 21 addon manifests. These are offline checks; updated independent clients must still confirm native discovery, threshold-level login/service controls, quote delivery and actual summons/portals. The Uber checkout remains behind remote main with uncommitted local work; no release/push performed.


## Origin merge — 2026-11-29

Preserved local 0.5.10 in branch codex/uber-preserved-0.5.10-20261129 (commit 51eec4a) and a verified 134-file working-tree snapshot plus Git bundle before pulling. Fast-forwarded main from 8f28b0f to origin/main ed93e41, then integrated the preservation branch. Retained origin's ruleset/faction matching, native discovery changes, checkmark filters and popup top-level/dragging fixes together with cyan controls, private summon log/selected-target announcements and level-based open providers. Five textual conflict files were reconciled (both guides, RealmScope, Roster, ServicePreferences).

Semantic integration: OpenProviders.ProviderDirectory honors origin's online/class/availability filters, online-first sorting and lastDirectoryCount for the empty-state hint. It no longer bypasses the new dropdown through its later override. Origin's clear-of-ETA checkbox x555/y-64 and width-constrained label supersede the earlier x570 placement; creator approval is not reintroduced. Native popup/gameplay validation remains pending. No public push, tag or upload performed.

Post-merge validation: all 45 integration-workspace suites pass; manifest audit compiles 131 Lua sources across 21 manifests. Portable repository checks also pass, including 42 current-manifest provider/filter/ruleset checks and private summon-log regression checks. Legacy test fixtures were updated to supply DriverClass and select offline-inclusive filters/find the creator by identity, reflecting origin defaults and online-first ordering. No gameplay acceptance is inferred. Both client TOCs remain 0.5.10 and byte-identical; final Protocol ordering and original SummonLog content were preserved. The earlier behind-origin status is resolved by this local merge; publication remains separate.


## Transparent minimap launcher — 0.5.11, 2026-11-29

Replace UberIcon.tga with transparent branding from owner Desktop/uberlogo.png (1254px source), converted to a 256px 32-bit alpha TGA. Existing 32px minimap icon, saved angle/drag and mailbox clicks remain. Splash artwork is unchanged. No generated redesign or opaque background; original transparent sources are preserved on the desktop. Native artwork/loading, minimap drag persistence and visual acceptance remain pending. No public push/upload performed.

Validation: affected guild (1,178 assertions / 24 module configurations), guild-map, vault/security, Uber notification/provider/public-private, flights, navigation-public and public-runtime-regressions pass. Manifest compilation passes 131 sources across 21 manifests. Transparent asset previews were visually inspected and zero-alpha pixels verified. New guild drag checks cover scale-correct saved angle, click suppression and update cleanup on stop/hide. These offline checks do not establish native UI appearance or persisted placement after an actual reload.


## Outer minimap rim — 0.5.12, 2026-11-29

Owner observed launchers covering the map. Fixed 82px placement (or the private toolkit corner anchor) did not adapt to enlarged minimaps. Center now follows half the native minimap width/height plus 28 UI pixels, enough for the full button diagonal and a gap. Square shape, when reported by GetMinimapShape, projects onto the outer rectangular rim. Existing public saved angles/drag behavior are preserved; private toolkit starts on the left (180 degrees) to separate defaults. A native OnSizeChanged hook recalculates placement without idle polling. Missing/invalid dimensions use 140px fallback. Map scale inheritance is retained. Native resized-map/shape/visual validation remains pending; no public publication performed.


## Successful summon count and cancellation — 0.5.13, 2026-12-02

SummonLog.SuccessfulCount counts only successHandled records (native acceptance, observed far-to-near arrival, or existing corroborated arrival evidence). Requests, ritual completion, failures and interrupted casts retain private attempt history but do not increase this count. Walk-up identifiers now explicitly say summon attempt, since their monotonic IDs identify history rather than successful deliveries. Reload preserves recorded success flags; old ritual-only history is not promoted.

CancelSummon gives a deduplicated local warning and, when order chat is enabled, a paced named party/raid cancellation update on FAILED/INTERRUPTED. STOP without a terminal result waits the existing ten seconds for late success before warning. Canceled rows cannot later count via arrival evidence. Existing identity, payment and delivery authority is unchanged. Regression: tests/uber-summon-log.lua covers failed/duplicate/late events and observed success counts. Native gameplay/event timing remains pending. GitHub source only; no publication or copy deployment.

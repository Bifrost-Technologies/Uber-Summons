## Private trade confirmation (0.5.7)

Confirmed trades and payment details are saved privately. Uber prints a local Trade confirmed message in your chat window, visible only to you. Payment confirmations never go to party/raid/whisper chat. Confirmation text omits amounts; amounts remain in the private log. Summon start/success announcements still go to your group.

## Automatic summon announcements (0.5.6)

Target the party/raid member and cast Ritual of Summoning normally. Uber captures that selected group member at cast start and announces summoning them. No rider panel is required. Switching targets afterward does not change the recorded recipient.

A native accepted-summon status or an observed not-nearby to nearby transition announces summon successful, once. The log distinguishes acceptance, observed proximity and corroborated arrival; proximity alone cannot prove how they traveled. Someone already nearby does not trigger a new-arrival confirmation. Payments are acknowledged without amounts. Keep Order chat ON in /uber log.

Native in-game verification remains pending.

## Reliable summon target (0.5.5)

Use /uber summon, select the rider, then click Summon. Uber's own physical spell button binds the recipient so the ticket/name announcement does not depend on missing spell-target data. No guild addon or Titans toolkit is needed. Requires a warlock with Ritual of Summoning; native helpers, reagents and spell rules still apply.

/uber log has a Summon rider button and private announcement status for troubleshooting. Ordinary action-bar/macro casts can only be named when the client exposes their target.

## Private summon log (0.5.1)

Open /uber log or /ubersummonlog, or click Private summon log in Uber. Native summons are recorded with local timestamps. Real active booking tickets appear in party/raid chat when the ritual is cast, with arrival unconfirmed until Uber's existing cast/customer-travel evidence corroborates it. Unbooked casts are labelled walk-ups.

The list, timestamps and payments stay private. Confirmed trades are saved; uncertain payment-to-order links are labelled inferred. Existing confirmed driver-mail receipt amounts are retained with the ticket. Chat updates can be turned off in the private log. Legacy guild summon history is imported once when its saved data is loaded, without inventing Uber tickets or deleting the original.

In-game ritual/chat/trade validation remains pending.

# Uber

One addon for Warlock summons, Mage portals, customers and eligible providers. Open **/uber**. Targets Forever Interface 16001; standalone, MIT, no required addon or executable dependency.

Current source: **0.5.0-beta.14**. This is a beta with live-client checks still required.

## Start here

- Drivers: browse eligible providers discovered by updated clients. Gray means offline/unconfirmed, not ready service.
- Book a summon: choose a provider, destination, group size, supplies and notes. Configure price/priority/tip options; Mage orders have a 22s minimum per portal cast.
- Schedule ahead: choose a local date/time up to 30 days ahead. Offline reservations remain local until the provider returns; receipt and manual acceptance are separate steps.
- Track & map: watch service status, chosen ETA and fresh provider location. Readiness whispers are clicked actions.
- Driver desk: level 30+ Warlocks and level 50+ Mages can open service without an application. Eligible providers open service at login by default; use the saved startup preference or close service as needed, inspect requests and quotes, accept reservations or start setup, and update camp status.
- Recruitment: see provider requirements and open Driver desk; no application or creator approval is required.
- Creator administration is supplied only in a separate private companion. Public Uber contains no provider management or creator census methods/UI. Clients accept moderation policy updates only from the native creator identity. Open-provider enrollment does not grant admin privileges. Remote class/level is self-reported; matching realm/faction and fresh presence are still required for immediate bookings.
- Receipts & delivery timeline: inspect timestamped cast, travel, native mailbox and reported evidence; filter by character or order.

## Delivery rules

A successful portal/summon cast, including an instant cast, is recorded while provider service is open. Delivery additionally requires a linked rider in the party, a matching customer transition within 180 seconds and the expected arrival map/position. Warlocks also require a native summon offer naming the provider. Single-person, single-rider service can complete automatically; group bookings stay open until all riders are accounted for. Unsupported/restricted observations remain unconfirmed. Client reports are not server-certified proof and do not reveal everyone who used an arbitrary Mage portal.

## Payments

Mages keep the entire configured 22s portal minimum. Additional service/priority charges split 20% house / 80% provider; tips belong entirely to the provider. Quotes name recipients and amounts. The house defaults to unaccented **Bifrost Titan** on the current realm, distinct from the accented creator identity. Native mail restrictions apply; no automatic cross-realm transfers.

Uber prepares recipient/reference text only; the player enters and sends money through WoW. Mail-send notices are not receipt proof. Matching native letters are observed only in the local character's open mailbox. Remote evidence reports wait locally while the creator is offline. No escrow or guaranteed refunds.

## Communication and privacy

Background discovery uses shared guild/group messages and confirmed online peers. Refresh driver can explicitly probe the selected provider. Offline reservations require a previously observed matching realm/faction and remain local until the provider is online; they are not delivered merely because they appear in your outbox.

Native addon packets do not open chat, paste text or intercept movement/typing. Visible readiness/guild requests are clicked native whispers. No automatic casting, movement, recruitment loop or C++ helper is included. Character names, order notes, schedules, reviews, prices and service evidence are saved locally with bounded retention. Avoid sensitive notes. Ordinary logout/reload persists records; crashes may lose recent changes. Editable addons are not tamper-proof financial ledgers or account-authentication servers.

On first login after this update, the supplied 1152×768 Uber Summons artwork appears in a centered 768×512 welcome window. Continue to highlight the minimap launcher, or use `/uberintro` to replay the guide. Private network-status reports wait for the accented creator character to confirm online; while it is offline, only the latest pending status is retained locally.

## Release checks

0.5.0-beta.13 is a beta candidate. Automated simulation is supplemented by required live mailbox, multiplayer, party/cast/arrival and UI checks. The commission model still requires platform-policy clarification. No claim of public acceptance, complete spell coverage, server-certified delivery or permanent global creator ownership is made. The addon is independent of Uber Technologies, Blizzard and CurseForge.

## Network activity and shared sessions

Open **Network & open sessions** in `/uber` for available summoner/portal-keeper counts, occupied drivers, fresh public-user observations and active camp destinations. Join an existing Ready/Setting up camp through the normal booking flow; native invitations, acceptance, payment and delivery still apply. Full reported camps disable joining. The green Connected indicator requires fresh peer traffic; discovery alone is not a successful connection.

The public statistics checkbox excludes your heartbeat from public counts. Its adjacent disclosure explains that your character identity, public/opt-out flag and recent activity still go privately to the fixed creator for admin census. Providers remain listed while offering service, and normal discovery/orders still expose their necessary sender identities to the involved providers. Only the creator can open the private census, including public opt-outs. No hidden-user roster is sent to other clients. Presence stays in memory, expires after 120 seconds and is not a permanent player history. Driver state is fresh for up to 90 seconds.

These are network observations, not exact realm population or a central-server census. Overlapping provider user counts use a conservative maximum rather than being added together. The creator must be online to receive private reports; clients must run the updated addon, and faction/realm/native transport limits still apply. Offline or opt-out clients are not magically discoverable. Heartbeats are paced, fan-out bounded and orders/receipts take priority over background packets.

An approved, service-active warlock who leads a native party requests raid conversion automatically outside combat. WoW permissions/confirmation restrictions remain respected. No automatic conversion back to party, disband, invitation acceptance or bypass is added; the provider handles those decisions.


Minimap & notifications (0.5.0-beta.3): Uber includes an in-game addon icon and a draggable minimap launcher. Left-click toggles Uber; right-click opens the virtual notification mailbox, also available with /ubermail and the header Mailbox button. Its badge counts unread items; the mailbox displays unread, read and total counts. Click an item to mark it read; hover to read the full text. Mark all read and Clear read manage the local history. Sound and popup notices can be disabled independently. The latest 100 notifications persist locally across reloads. Validated order updates and selected reservation/application/delivery/mail-observation events create notices. Notifications require WoW and Uber to be running; the virtual mailbox is separate from the native in-game mailbox and does not deliver offline addon packets or prove payment.


Roster presence: ONLINE on your own card means your character is logged in. Opening bookings in Driver desk enables service availability and provider counts; closing bookings keeps your provider card listed for advance reservations. Remote availability requires fresh provider data and is not inferred from a duplicate record. Duplicate directory entries are collapsed by character identity without combining different characters or stripping accents. Header mailbox and guild controls have separate positions. UI sounds follow the notification sound preference.

Realm/faction update: booking requires a matching published realm and faction. Unknown or incompatible providers are dimmed and cannot be selected for booking. The top realm filter accepts an exact realm name; blank shows all known records. Network discovery remains limited by native addon transport. /summonhelpers opens editable click-help requests, with town/region WHO scope and an explicit paced send/stop batch. Tests skipped for this beta.

Phase keepers (beta 6): /uberphase or Phase keepers in /uber. Any class can offer a temporary party invite independently of summon/portal driver approval. Host starts OFF on login. Discovery uses guild addon messages and previously heard keepers; native transport does not provide a global or cross-faction directory. Requests are same realm/faction/zone and expire after 30 seconds. Host must be solo, outdoors, grounded, out of combat and off taxi. Host Invite/Decline popup issues a native party invite on acceptance; the guest still accepts the game invitation. Labels are manually entered and unverified; no automatic layer detection or successful swap claim, automatic group leaving, or imported LayerSwap protocol/source is included. Actual layer changes and limits belong to the server. Tests skipped; no live validation.

Beta 7 keeper availability: local per-character invitation attempts are limited to six per rolling ten minutes and retained across reloads. This is a conservative addon host budget, not the server’s guest layer-change quota. Rows show remaining invitations, pause state and cooldown countdown. Enabled hosting automatically pauses on cooldown/busy conditions and resumes when eligible; explicit OFF cancels resumption. Every acceptance rechecks the budget before inviting. Manual layer labels remain unverified; no successful movement is inferred from a party invite.

Beta 8: approved Warlock/Mage drivers open service at login by default. Driver desk offers Remember service ON/OFF after restart; enable it while closed to remain closed on the next login. Choices are per character/realm. Explicit OFF remains respected for the current session; disabling Remember restores the default-open behavior on the next login. Old active camps are not resumed by startup availability. Phase keeper hosting remains a separate opt-in feature.

Feature audit (2026-11-20): driver realm/faction metadata now expires after 90 seconds rather than trusting an old saved scope indefinitely. Region helper outreach includes town-area rows only after the prepared native WHO query was observed; otherwise it explicitly falls back to exact-area matches. Exact town is an exact reported area, not physical proximity. Layer labels are manual, keeper budgets count local invitation attempts, and native cross-realm/global discovery is not implemented.

## Network diagnostics (0.5.0-beta.14)

Repeated discovery/status replies previously printed the generic delivery warning
for background failures. These now stay out of chat, with a 30-second failed-endpoint
backoff and dispatch-time reachability check. Ride requests/receipts are retained;
actionable failures name the packet, endpoint and native send result, at most once
per 30 seconds. Run `/uber network` to see up to five recent metadata-only failures
and any native sender/query that triggered a reply. This is not evidence of an
attack or a new ride; check the incoming requests list for actual rider requests.
Records are bounded to 50 and reset on reload. A send success is not delivery proof.


Provider eligibility (0.5.10): anyone with a level 30+ Warlock or level 50+ Mage can open service from Driver desk without applying. Both provider and rider need this update for open-provider discovery. Native guild/group channels and realm/faction booking limits apply.

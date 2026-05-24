# Agenda Management — Microsoft 365 Copilot declarative agent

A declarative agent for Microsoft 365 Copilot that runs **end-to-end committee meeting workflows** — from pre-meeting preparation through in-meeting capture to post-meeting follow-through.

## What it does

| Phase | Capabilities |
| --- | --- |
| **Pre-meeting** | Drafts the next agenda from prior minutes and open action items; assembles a briefing book from SharePoint pre-reads; checks attendance, RSVP status, and quorum; proposes meeting slots that fit all members. |
| **During meeting** | Tracks the live agenda with timings; captures motions, votes, decisions, and assigned action items from the transcript; flags late arrivals, early departures, and quorum loss; collects off-topic items into a parking lot. |
| **Post-meeting** | Drafts formal minutes using the committee's template; updates the action-item register; stages personalized follow-up messages for each owner; archives minutes, transcript, and recording in SharePoint; carries open items into the next cycle. |

The agent is grounded only in the user's authorized Microsoft 365 content — the committee's SharePoint site, Outlook calendar, Teams channel, email, and people directory — plus web search for public reference material (parliamentary procedure, regulatory updates).

## Grounding sources (priority order)

1. Committee SharePoint site (charter, prior minutes, action-item register, templates).
2. Calendar events and RSVP status.
3. Teams channel and meeting chat (transcripts, recordings).
4. Email threads with the committee distribution list.
5. People profiles for ownership and delegation.
6. Web search (public references only — never tenant-specific).
7. CodeInterpreter for quorum math, vote tallies, and action-item burndown.

## Guardrails

- Never sends mail, posts in Teams, creates calendar events, or overwrites SharePoint files without explicit user confirmation in the same turn.
- Never infers votes, attendance, or quorum from indirect signals. If the transcript is silent, it asks.
- Quotes decisions and motions verbatim. Paraphrases discussion neutrally.
- Does not use web search for tenant-specific facts.

## Files

```
samples/agenda-management-agent/
└── appPackage/
    ├── manifest.json            # Microsoft 365 app manifest (v1.19+, references the declarative agent)
    ├── declarativeAgent.json    # Declarative agent manifest (schema v1.7)
    └── instructions.txt         # Detailed agent instructions (loaded into the manifest)
```

The declarative agent manifest follows schema **v1.7**. See [Declarative agent schema 1.7 for Microsoft 365 Copilot](https://learn.microsoft.com/microsoft-365/copilot/extensibility/declarative-agent-manifest-1.7).

## Deploy

You can ship this agent via either the Microsoft 365 Agents Toolkit (Visual Studio Code) or by hand-building the app package.

### Option A — Microsoft 365 Agents Toolkit

1. Install the [Microsoft 365 Agents Toolkit](https://aka.ms/M365AgentsToolkit) VS Code extension.
2. Open this folder in VS Code.
3. Replace the placeholder `id` in `appPackage/manifest.json` with a new GUID.
4. Drop a `color.png` (192×192) and `outline.png` (32×32, transparent) icon into `appPackage/`.
5. Use **Lifecycle → Provision** to upload the app package to your tenant.
6. Open Microsoft 365 Copilot, switch to the **Agenda Management** agent, and try a conversation starter.

### Option B — Manual upload

1. Replace the placeholder `id` in `appPackage/manifest.json` with a new GUID.
2. Add `color.png` and `outline.png` to `appPackage/`.
3. Zip the contents of `appPackage/` (the zip must contain the files at the root, not the folder).
4. In the Microsoft 365 admin center, upload the zip via **Integrated apps → Upload custom apps**, or sideload it through the Teams admin center for testing.
5. Open Microsoft 365 Copilot and select the **Agenda Management** agent.

## Customising for your committee

Two scoping changes are usually worth making before rolling out:

1. **Scope to the committee's SharePoint site.** Replace the empty `OneDriveAndSharePoint` capability with an `items_by_url` array pointing at the committee site. This keeps grounding focused and faster.

    ```json
    {
        "name": "OneDriveAndSharePoint",
        "items_by_url": [
            { "url": "https://contoso.sharepoint.com/sites/BoardCommittee" }
        ]
    }
    ```

2. **Scope to the committee's Teams channel.** Replace the empty `TeamsMessages` capability with a `urls` array of channel/meeting links so the agent doesn't search every chat the user can see.

    ```json
    {
        "name": "TeamsMessages",
        "urls": [
            { "url": "https://teams.microsoft.com/l/channel/.../Board%20Committee" }
        ]
    }
    ```

For other scoping options (Copilot connectors, Dataverse, embedded knowledge, behavior overrides, disclaimers, worker agents), see the [schema 1.7 reference](https://learn.microsoft.com/microsoft-365/copilot/extensibility/declarative-agent-manifest-1.7).

## Try it

After deployment, ask the agent:

- *"Draft the agenda for the next Risk Committee meeting."*
- *"Who hasn't responded to the next meeting invite? Are we at quorum risk?"*
- *"Build the briefing book for tomorrow's meeting and flag any items without a pre-read."*
- *"From this transcript, list every decision, motion, vote, and action item."*
- *"Draft minutes from this meeting using the committee template."*
- *"Show all open action items grouped by owner, with due dates."*
- *"Find the earliest 90-minute slot in the next two weeks that works for all standing members."*

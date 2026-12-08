# NotifyX integration guide

NotifyX provides browser toast notifications without a framework dependency. Use it
for status notifications, promises, or async jobs whose progress changes over time.

```sh
npm install notifyx
```

```js
import NotifyX from "notifyx";
import "notifyx/style.css";

NotifyX.success("Settings saved");
```

In Next.js App Router, call the API from a Client Component event handler or
effect. In Vue, call it from a component event handler or client lifecycle hook.

## Job progress

```js
const job = NotifyX.stream({ loadingMessage: "Starting report…" });
job.set("Writing summary…");
job.success("Report ready");
```

Use `set` for status replacement and `update` for appended text. Use `error`
when a job fails. To cancel, abort the underlying work in your application,
stop forwarding updates, and call `dismiss` on the controller. Keep model and
tool output in plain-text message fields.

Run `bun run build:all`, serve the repository root over HTTP, and open
[`example/ai-job.html`](../example/ai-job.html). The demo simulates progress,
cancellation, failure, and retry without API credentials.

## Migrating React toasts

Replace a Sonner or React Hot Toast `toast.success("Saved")` call with
`NotifyX.success("Saved")`. Import the NotifyX stylesheet once in the app and
remove the old toaster once all calls to the previous library have migrated.
For JSX-based custom content or headless hooks, compare the APIs before migrating.

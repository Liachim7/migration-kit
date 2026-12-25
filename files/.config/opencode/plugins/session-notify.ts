import { Plugin } from "@opencode/plugin"
import { execFile } from "node:child_process"

/**
 * Sends a desktop notification with the session title (chat summary)
 * when an agent execution finishes in a session.
 */
export default Plugin.define({
  id: "session-notify",
  async setup(ctx) {
    const controller = new AbortController()

    void (async () => {
      const events = ctx.event.subscribe({
        types: [
          "session.execution.succeeded",
          "session.execution.failed",
          "session.execution.interrupted",
        ],
        signal: controller.signal,
      })

      for await (const event of events) {
        const sessionID = event.data.sessionID
        let title = "OpenCode"
        try {
          const session = await ctx.session.get({ sessionID })
          if (session.title) title = session.title
        } catch {
          // keep the fallback title
        }

        const state =
          event.type === "session.execution.succeeded"
            ? "ответ готов"
            : event.type === "session.execution.failed"
              ? "ошибка выполнения"
              : "выполнение прервано"
        const urgency = event.type === "session.execution.succeeded" ? "normal" : "critical"

        execFile("notify-send", ["-a", "OpenCode", "-u", urgency, title, state], () => {})
      }
    })().catch(() => {})

    return () => controller.abort()
  },
})

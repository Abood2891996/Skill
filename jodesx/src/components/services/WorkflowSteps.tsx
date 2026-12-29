import type { Service } from "@/content/types";
import { fmt, getUi, type Locale } from "@/i18n";

/** A service's workflow in reading order: the step, what happens, and what is checked before moving on. */
export function WorkflowSteps({ service, locale }: { service: Service; locale: Locale }) {
  const ui = getUi(locale);
  return (
    <ol className="border-t border-line-strong">
      {service.workflow.map((s, i) => (
        <li key={s.id} className="grid gap-x-10 gap-y-3 border-b border-line py-7 md:grid-cols-[14rem_1fr] lg:grid-cols-[14rem_1fr_17rem]">
          <h3 className="type-title">
            <span className="sr-only">{fmt(ui.common.stepPrefix, { n: i + 1 })}</span>
            {s.label}
          </h3>
          <div className="max-w-[60ch]">
            <p className="text-fg-muted">{s.detail}</p>
            {s.branch && (
              <p className="mt-4 border-t border-line pt-4 text-fg-muted">
                <strong className="font-semibold text-fg">{s.branch.label}.</strong> {s.branch.detail}
              </p>
            )}
          </div>
          <p className="md:col-start-2 lg:col-start-3">
            <span className="block text-sm text-fg-muted">{ui.service.checked}</span>
            <mark className="font-medium">{s.checkpoint}</mark>
          </p>
        </li>
      ))}
    </ol>
  );
}

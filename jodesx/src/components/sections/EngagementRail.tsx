/** The engagement in order, from the client's requirement to the report. */
export function EngagementRail({ steps }: { steps: readonly { id: string; label: string; body: string }[] }) {
  return (
    <ol className="grid gap-x-8 gap-y-8 sm:grid-cols-2 lg:grid-cols-3">
      {steps.map((step) => (
        <li key={step.id} className="border-t border-line-strong pt-4">
          <h3 className="font-semibold">{step.label}</h3>
          <p className="mt-1.5 text-fg-muted">{step.body}</p>
        </li>
      ))}
    </ol>
  );
}

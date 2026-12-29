/** The four parts of the quality cycle. */
export function QualityLoop({ steps }: { steps: { title: string; body: string }[] }) {
  return (
    <ol className="grid gap-x-10 gap-y-8 sm:grid-cols-2">
      {steps.map((s) => (
        <li key={s.title}>
          <h3 className="type-title">{s.title}</h3>
          <p className="mt-1.5 text-fg-muted">{s.body}</p>
        </li>
      ))}
    </ol>
  );
}

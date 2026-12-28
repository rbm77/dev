import { Card, CardContent } from "@/components/ui/card";

type SummaryCardProps = {
  /** Main value of the record (amount, percentage). */
  value: React.ReactNode;
  /** Line below the value (student, frequency). */
  subtitle: React.ReactNode;
  facts: readonly { label: string; value: React.ReactNode }[];
};

/** Key data of a record at a glance, above its form. */
export function SummaryCard({ value, subtitle, facts }: SummaryCardProps) {
  return (
    <Card className="mb-6">
      <CardContent className="gap-4 xl:flex-row xl:items-center xl:justify-between xl:gap-10">
        <div className="min-w-0">
          <p className="font-heading text-3xl leading-tight font-bold">{value}</p>
          <p className="mt-1 font-medium break-words">{subtitle}</p>
        </div>
        <dl className="grid grid-cols-2 gap-x-6 gap-y-3 border-t pt-4 md:flex md:flex-wrap md:gap-x-10 xl:max-w-7/10 xl:shrink-0 xl:border-0 xl:pt-0">
          {facts.map((fact) => (
            <div key={fact.label} className="min-w-0">
              <dt className="text-sm text-muted-foreground">{fact.label}</dt>
              <dd className="break-words tabular-nums">{fact.value}</dd>
            </div>
          ))}
        </dl>
      </CardContent>
    </Card>
  );
}

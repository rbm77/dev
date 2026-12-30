import { Card, CardContent } from "@/components/ui/card";

type AuthCardProps = {
  title: string;
  description?: string;
  children: React.ReactNode;
};

/** Card of the access pages (sign in, password reset). Same as the entry screen of the Android app. */
export function AuthCard({ title, description, children }: AuthCardProps) {
  return (
    <Card className="rounded-2xl border-0 shadow-md">
      <CardContent className="gap-6">
        <div>
          <h1 className="text-2xl leading-tight font-bold">{title}</h1>
          {description && <p className="mt-1 text-base text-pretty text-muted-foreground">{description}</p>}
        </div>
        {children}
      </CardContent>
    </Card>
  );
}

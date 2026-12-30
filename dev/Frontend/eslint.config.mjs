import { defineConfig, globalIgnores } from "eslint/config";
import nextVitals from "eslint-config-next/core-web-vitals";
import nextTs from "eslint-config-next/typescript";

const eslintConfig = defineConfig([
  ...nextVitals,
  ...nextTs,
  {
    // Everything that takes time goes through the waiting screen (docs/diseno.md, section 8.1).
    files: ["src/**/*.{ts,tsx}"],
    ignores: ["src/components/ui/**", "src/components/shared/busy.tsx", "src/components/shared/link.tsx"],
    rules: {
      "no-restricted-imports": [
        "error",
        {
          paths: [
            { name: "next/link", message: "Usa @/components/shared/link." },
            { name: "next/navigation", importNames: ["useRouter"], message: "Usa useAppRouter de @/components/shared/busy." },
            { name: "react", importNames: ["useTransition"], message: "Usa useBusyAction de @/components/shared/busy." },
          ],
        },
      ],
    },
  },
  // Override default ignores of eslint-config-next.
  globalIgnores([
    // Default ignores of eslint-config-next:
    ".next/**",
    "out/**",
    "build/**",
    "next-env.d.ts",
  ]),
]);

export default eslintConfig;

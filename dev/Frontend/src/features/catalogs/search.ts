import "server-only";

import type { ComboboxItem } from "@/components/shared/entity-combobox";
import { apiGet, type Paged } from "@/lib/api";
import { fullName } from "@/lib/format";
import type { StudentListItem } from "./types";

const SEARCH_LIMIT = 10;

type NamedRow = { id: number; name?: string; lastName?: string; identityDocument?: string };

/** Looks for the text in the chosen column (PERSON_SEARCH_FIELDS). */
async function searchByText<T extends NamedRow>(path: string, term: string, by: string): Promise<T[]> {
  return (await apiGet<Paged<T>>(path, { search: term, searchBy: by, page: 1, pageSize: SEARCH_LIMIT })).items;
}

export async function searchStudents(term: string, by: string): Promise<ComboboxItem[]> {
  const students = await searchByText<StudentListItem>("/students", term, by);
  return students.map((student) => ({
    value: String(student.id),
    label: fullName(student.name, student.lastName),
    detail: [student.identityDocument, student.isActive ? null : "Inactivo"].filter(Boolean).join(" · ") || undefined,
  }));
}

export async function searchUsers(term: string, by: string): Promise<ComboboxItem[]> {
  const users = await searchByText<NamedRow & { username?: string }>("/users", term, by);
  return users.map((user) => ({
    value: String(user.id),
    label: fullName(user.name, user.lastName),
    detail: user.username,
  }));
}

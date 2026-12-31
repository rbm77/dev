const firstLetter = (text = "") => [...text.trim()][0] ?? "";

/** First letter of the name and of the first surname. Without a name, the one of the username. */
export function initialsOf({ name, lastName, username }: { name?: string; lastName?: string; username?: string }): string {
  const initials = firstLetter(name) ? firstLetter(name) + firstLetter(lastName) : firstLetter(username);
  return (initials || "?").toLocaleUpperCase("es");
}

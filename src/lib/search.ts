/**
 * Comparación de texto para el buscador del inicio.
 * Ignora acentos, mayúsculas y guiones.
 */

export function fold(value: string): string {
  return value
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .toLowerCase()
    .replace(/[^a-z0-9\s]/g, " ")
    .replace(/\s+/g, " ")
    .trim();
}

/** 100 exacto, 80 empieza igual, 70 todas las palabras, 60 contiene la frase. */
export function scoreMatch(
  text: string | null | undefined,
  query: string,
): number {
  const hay = fold(text || "");
  const q = fold(query);
  if (!q || !hay) return 0;
  if (hay === q) return 100;
  if (q.length < 2) return 0;
  if (hay.startsWith(q)) return 80;
  const words = q.split(" ").filter((word) => word.length > 2);
  if (
    words.length > 1 &&
    words.every((word) => hay.split(" ").some((token) => token.includes(word)))
  ) {
    return 70;
  }
  if (hay.includes(q)) return 60;
  return 0;
}

export function bestScore(
  parts: Array<string | null | undefined>,
  query: string,
): number {
  return parts.reduce((max, part) => Math.max(max, scoreMatch(part, query)), 0);
}

/** Una mención en un texto largo no debe ganar a un título. */
export function mentionScore(
  text: string | null | undefined,
  query: string,
): number {
  return scoreMatch(text, query) > 0 ? 45 : 0;
}

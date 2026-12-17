import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import { redirect } from "next/navigation";
import { circuitoCategories, getAllCircuitos } from "@/data/circuitos";
import CircuitosExplorer from "@/components/circuitos/CircuitosExplorer";
import SearchBanner from "@/components/SearchBanner";
import { bestScore, mentionScore } from "@/lib/search";

export const metadata: Metadata = {
  title: "Circuitos y Paquetes | CAREK Turismo",
  description:
    "Itinerarios de varios días por Chiapas, Campeche, el Caribe y circuitos combinados. Descubre paquetes con CAREK.",
};

export default async function CircuitosPage({
  searchParams,
}: {
  searchParams: Promise<{ q?: string }>;
}) {
  const { q } = await searchParams;
  const query = q?.trim() || "";
  let categories = circuitoCategories;

  if (query) {
    const scored = getAllCircuitos().map((circuito) => ({
      circuito,
      score: Math.max(
        bestScore([circuito.name, circuito.id, circuito.summary], query),
        mentionScore(circuito.description, query),
      ),
      titleScore: bestScore([circuito.name, circuito.id], query),
    }));
    const strong = scored.filter((hit) => hit.titleScore >= 80);
    const named = scored.filter((hit) => hit.titleScore >= 60);

    if (strong.length === 1) {
      redirect(`/circuitos/${strong[0].circuito.id}`);
    }
    if (strong.length === 0 && named.length === 1) {
      redirect(`/circuitos/${named[0].circuito.id}`);
    }

    const ids = new Set(
      scored.filter((hit) => hit.score >= 45).map((hit) => hit.circuito.id),
    );

    for (const category of circuitoCategories) {
      const categoryScore = bestScore([category.title, category.id], query);
      if (categoryScore >= 60) {
        for (const circuito of category.circuitos) ids.add(circuito.id);
      }
    }

    categories = circuitoCategories
      .map((category) => ({
        ...category,
        circuitos: category.circuitos.filter((circuito) => ids.has(circuito.id)),
      }))
      .filter((category) => category.circuitos.length > 0);
  }

  const resultCount = categories.reduce(
    (total, category) => total + category.circuitos.length,
    0,
  );

  return (
    <main className="min-h-screen bg-white">
      {/* ========== HERO ========== */}
      <section className="relative flex h-[55vh] min-h-[400px] items-center justify-center overflow-hidden sm:h-[60vh] sm:min-h-[420px]">
        <Image
          src="/vacas.jpg"
          alt="Paisaje de viaje"
          fill
          priority
          className="object-cover"
          sizes="100vw"
        />
        <div className="absolute inset-0 bg-black/5" />
        <div className="absolute inset-0 bg-gradient-to-b from-black/40 via-black/30 to-black/60" />

        <div className="relative z-10 mx-auto max-w-4xl px-6 text-center">
          <div className="mb-4">
            <span className="inline-flex items-center gap-2 text-xs font-medium uppercase tracking-[2px] text-white/70">
              Inicio / Circuitos
            </span>
          </div>
          <h1 className="mb-4 text-4xl font-bold tracking-tight text-white md:text-5xl lg:text-6xl">
            Circuitos y Paquetes
          </h1>
          <p className="mx-auto max-w-2xl text-lg text-white/85 md:text-xl">
            Itinerarios de varios días diseñados para que vivas lo mejor de cada
            destino. Explora las opciones en el menú y abre el detalle de cada
            circuito.
          </p>
        </div>
      </section>

      {query ? (
        <div
          id={resultCount === 0 ? "resultados" : undefined}
          className="mx-auto max-w-7xl px-6 pt-10"
        >
          <SearchBanner
            query={query}
            count={resultCount}
            clearHref="/circuitos#resultados"
          />
          {resultCount === 0 ? (
            <div className="rounded-2xl border border-dashed border-slate-200 bg-slate-50 px-6 py-14 text-center">
              <p className="font-medium text-slate-700">
                No hay circuitos para “{query}”.
              </p>
              <Link
                href="/circuitos"
                className="mt-4 inline-block text-sm font-semibold text-primary-700"
              >
                Ver todos los circuitos
              </Link>
            </div>
          ) : null}
        </div>
      ) : null}

      {resultCount > 0 ? (
        <CircuitosExplorer categories={categories} />
      ) : null}
    </main>
  );
}

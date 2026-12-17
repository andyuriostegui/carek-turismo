import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import { redirect } from "next/navigation";
import { ArrowRight, Compass, MessageCircle } from "lucide-react";
import CategoryCard from "@/components/tours/CategoryCard";
import SearchBanner from "@/components/SearchBanner";
import ToursDestinosNav from "@/components/tours/ToursDestinosNav";
import { tourCategories } from "@/data/tours";
import { getActiveDestinos, getSearchableTours } from "@/lib/tours-server";
import {
  formatPriceFrom,
  getDestinoImage,
  getTourImage,
  whatsappTourUrl,
  type Destino,
  type Tour,
} from "@/lib/tours";
import type { TourCategory } from "@/data/tours";
import { bestScore, mentionScore } from "@/lib/search";

export const metadata: Metadata = {
  title: "Nuestros Tours | CAREK Turismo",
  description:
    "Explora tours en Costa Maya, Chichén Itzá, Cancún, Cozumel, Mérida, Campeche, Chiapas, Tabasco y Holbox. Experiencias inolvidables con CAREK.",
};

function destinoToCategory(destino: Destino): TourCategory {
  const staticMatch = tourCategories.find((c) => c.slug === destino.slug);
  return {
    slug: destino.slug,
    name: staticMatch?.name || `Tours en ${destino.nombre}`,
    shortName: destino.nombre,
    description:
      destino.descripcion ||
      staticMatch?.description ||
      `Descubre experiencias en ${destino.nombre} con CAREK.`,
    image: getDestinoImage(destino.slug, destino.imagen_url),
    imageAlt: staticMatch?.imageAlt || destino.nombre,
  };
}

export default async function ToursPage({
  searchParams,
}: {
  searchParams: Promise<{ q?: string }>;
}) {
  const { q } = await searchParams;
  const query = q?.trim() || "";
  const { destinos, fetchError } = await getActiveDestinos();

  const categories: TourCategory[] =
    destinos.length > 0
      ? destinos.map(destinoToCategory)
      : tourCategories;

  let visibleCategories = categories;
  let matchingTours: Tour[] = [];

  if (query) {
    const destinoHits = categories.map((category) => {
      const nameScore = bestScore(
        [category.shortName, category.name, category.slug],
        query,
      );
      return {
        category,
        nameScore,
        score: Math.max(nameScore, mentionScore(category.description, query)),
      };
    });

    let tourHits: { tour: Tour; titleScore: number; score: number }[] = [];
    if (destinos.length > 0) {
      const searched = await getSearchableTours();
      tourHits = searched.tours
        .map((tour) => {
          const titleScore = bestScore([tour.titulo, tour.slug], query);
          return {
            tour,
            titleScore,
            score: Math.max(
              titleScore,
              mentionScore(tour.descripcion_corta, query),
            ),
          };
        })
        .filter((hit) => hit.score >= 45)
        .sort((a, b) => b.titleScore - a.titleScore || b.score - a.score);
    }

    const bestTourTitle = tourHits.reduce(
      (max, hit) => Math.max(max, hit.titleScore),
      0,
    );
    const strongDestinos = destinoHits.filter((hit) => hit.nameScore >= 80);
    const namedDestinos = destinoHits.filter((hit) => hit.nameScore >= 60);
    const titledTours = tourHits.filter((hit) => hit.titleScore >= 60);

    if (
      strongDestinos.length === 1 &&
      strongDestinos[0].nameScore >= bestTourTitle
    ) {
      redirect(`/tours/${strongDestinos[0].category.slug}`);
    }

    if (titledTours.length === 1 && namedDestinos.length === 0) {
      const destinoSlug = titledTours[0].tour.destinos?.slug;
      if (destinoSlug) {
        redirect(`/tours/${destinoSlug}/${titledTours[0].tour.slug}`);
      }
    }

    if (namedDestinos.length === 1 && titledTours.length === 0) {
      redirect(`/tours/${namedDestinos[0].category.slug}`);
    }

    visibleCategories = destinoHits
      .filter((hit) => hit.score >= 45)
      .map((hit) => hit.category);
    matchingTours = tourHits.map((hit) => hit.tour);
  }

  const destinoTabs = categories.map((c) => ({
    slug: c.slug,
    label: c.shortName,
  }));
  const resultCount = visibleCategories.length + matchingTours.length;

  const wa = whatsappTourUrl();

  return (
    <main className="bg-white">
      {/* ========== HERO ========== */}
      <section className="relative flex h-[70vh] min-h-[520px] items-center justify-center overflow-hidden">
        <Image
          src="https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1920&q=80"
          alt="Playa de Cancún"
          fill
          priority
          className="object-cover"
          sizes="100vw"
          unoptimized
        />
        <div className="absolute inset-0 bg-black/5" />
        <div className="absolute inset-0 bg-gradient-to-b from-black/40 via-black/30 to-black/60" />

        <div className="relative z-10 mx-auto max-w-4xl px-6 text-center">
          <div className="mb-4">
            <span className="inline-flex items-center gap-2 text-xs font-medium uppercase tracking-[2px] text-white/70">
              Inicio / Tours
            </span>
          </div>

          <h1 className="mb-6 text-5xl font-bold tracking-tight text-white sm:text-6xl md:text-7xl">
            Nuestros Tours
          </h1>

          <p className="mx-auto mb-10 max-w-2xl text-lg text-white/85 md:text-xl">
            Elige un destino y descubre experiencias diseñadas para que vivas el
            Caribe y la cultura maya sin preocupaciones.
          </p>
        </div>
      </section>

      {/* ========== SUB-NAVBAR DE DESTINOS ========== */}
      <ToursDestinosNav destinos={destinoTabs} />

      {/* ========== CONTENIDO ========== */}
      <section id="destinos" className="scroll-mt-24 py-16 sm:py-20 lg:py-24">
        <div className="mx-auto max-w-7xl px-6">
          <div className="mb-10 flex flex-col gap-4 sm:mb-12 sm:flex-row sm:items-end sm:justify-between">
            <div className="max-w-xl">
              <span className="mb-4 inline-flex items-center gap-2 rounded-full border border-primary-100 bg-primary-50 px-3 py-1.5 text-xs font-semibold uppercase tracking-wide text-primary-900">
                <Compass size={14} className="text-primary-700" />
                {query
                  ? `${resultCount} ${resultCount === 1 ? "resultado" : "resultados"}`
                  : `${categories.length} destinos · Experiencias únicas`}
              </span>
              <h2 className="text-2xl font-bold tracking-tight text-[#0f172a] sm:text-3xl">
                {query ? `Resultados para “${query}”` : "Explora por destino"}
              </h2>
              <p className="mt-2 text-base leading-relaxed text-slate-600">
                {query
                  ? "Elige un destino o abre el tour que coincide con tu búsqueda."
                  : "Desde playas vírgenes hasta maravillas arqueológicas. Selecciona una categoría para ver los tours disponibles."}
              </p>
            </div>
          </div>

          {query ? (
            <SearchBanner
              query={query}
              count={resultCount}
              clearHref="/tours#destinos"
            />
          ) : null}

          {fetchError && destinos.length === 0 ? (
            <div className="mb-8 rounded-2xl border border-amber-200 bg-amber-50 px-6 py-6 text-center text-sm text-amber-900">
              No se pudo conectar con la base de datos. Mostrando destinos de
              referencia.
            </div>
          ) : null}

          {query && resultCount === 0 ? (
            <div className="rounded-2xl border border-dashed border-slate-200 bg-slate-50 px-6 py-14 text-center">
              <p className="font-medium text-slate-700">
                No hay tours ni destinos para “{query}”.
              </p>
              <p className="mt-2 text-sm text-slate-500">
                Prueba con Cancún, Holbox, Bacalar o Chichén Itzá.
              </p>
            </div>
          ) : null}

          {visibleCategories.length > 0 ? (
            <div className="grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-3 lg:gap-7">
              {visibleCategories.map((category) => (
                <div
                  key={category.slug}
                  className="group transition-all duration-200 active:scale-[0.985]"
                >
                  <CategoryCard category={category} />
                </div>
              ))}
            </div>
          ) : null}

          {matchingTours.length > 0 ? (
            <div className={visibleCategories.length > 0 ? "mt-12" : ""}>
              <h3 className="mb-6 text-xl font-bold tracking-tight text-slate-900">
                Tours
              </h3>
              <div className="grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-3 lg:gap-7">
                {matchingTours.map((tour) => {
                  const destinoSlug = tour.destinos?.slug;
                  const href = destinoSlug
                    ? `/tours/${destinoSlug}/${tour.slug}`
                    : "/tours";
                  const price = formatPriceFrom(tour);
                  return (
                    <Link
                      key={tour.id}
                      href={href}
                      className="group flex flex-col overflow-hidden rounded-2xl border border-slate-200/80 bg-white shadow-md shadow-slate-100/80 transition hover:-translate-y-0.5 hover:border-primary-200 hover:shadow-xl"
                    >
                      <div className="relative h-48 overflow-hidden bg-slate-100">
                        {/* Las fotos pueden venir de Supabase Storage. */}
                        <img
                          src={getTourImage(tour, destinoSlug)}
                          alt={tour.titulo}
                          className="h-full w-full object-cover transition duration-500 group-hover:scale-105"
                        />
                      </div>
                      <div className="flex flex-1 flex-col p-5">
                        <p className="text-xs font-semibold uppercase tracking-wide text-primary-700">
                          {tour.destinos?.nombre || "Tour"}
                          {tour.duracion ? ` · ${tour.duracion}` : ""}
                        </p>
                        <h4 className="mt-1 text-lg font-bold text-slate-900 group-hover:text-primary-800">
                          {tour.titulo}
                        </h4>
                        {price ? (
                          <p className="mt-3 text-sm font-semibold text-slate-600">
                            {price}
                          </p>
                        ) : null}
                      </div>
                    </Link>
                  );
                })}
              </div>
            </div>
          ) : null}
        </div>
      </section>

      {/* CTA inferior */}
      <section className="pb-16 sm:pb-20 lg:pb-24">
        <div className="mx-auto max-w-7xl px-6">
          <div className="flex flex-col gap-6 rounded-2xl bg-[#0f172a] px-6 py-10 text-white sm:rounded-3xl sm:px-10 sm:py-12 md:flex-row md:items-center md:justify-between">
            <div className="max-w-lg">
              <p className="mb-2 text-xl font-bold tracking-tight sm:text-2xl">
                ¿Buscas algo a medida?
              </p>
              <p className="text-sm leading-relaxed text-white/65 sm:text-base">
                Armamos tours personalizados para familias, grupos y empresas.
                Cuéntanos qué imaginas y lo hacemos realidad.
              </p>
            </div>
            <div className="flex shrink-0 flex-col gap-3 sm:flex-row">
              <a
                href={wa}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex items-center justify-center gap-2 rounded-full bg-[#25D366] px-7 py-3.5 text-sm font-semibold text-white shadow-lg shadow-emerald-900/20 transition-colors hover:bg-[#1ebe57]"
              >
                <MessageCircle size={16} />
                WhatsApp
              </a>
              <Link
                href="/#contacto"
                className="inline-flex items-center justify-center gap-2 rounded-full bg-primary-600 px-7 py-3.5 text-sm font-semibold text-white shadow-lg shadow-primary-600/25 transition-colors hover:bg-primary-500"
              >
                Pedir cotización
                <ArrowRight size={16} />
              </Link>
            </div>
          </div>
        </div>
      </section>
    </main>
  );
}

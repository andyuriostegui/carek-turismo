import Link from "next/link";

type SearchBannerProps = {
  query: string;
  count: number;
  clearHref: string;
};

export default function SearchBanner({
  query,
  count,
  clearHref,
}: SearchBannerProps) {
  return (
    <div className="mb-8 flex flex-col gap-3 rounded-2xl border border-primary-100 bg-primary-50 px-5 py-4 sm:flex-row sm:items-center sm:justify-between">
      <p className="text-sm text-primary-950">
        {count === 0 ? (
          <>
            No encontramos resultados para{" "}
            <strong className="font-semibold">“{query}”</strong>.
          </>
        ) : (
          <>
            {count} {count === 1 ? "resultado" : "resultados"} para{" "}
            <strong className="font-semibold">“{query}”</strong>.
          </>
        )}
      </p>
      <Link
        href={clearHref}
        className="text-sm font-semibold text-primary-800 hover:text-primary-600"
      >
        Ver todo
      </Link>
    </div>
  );
}

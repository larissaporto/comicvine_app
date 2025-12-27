import { Head } from "@inertiajs/react";

type IssueProps = {
    resourceId: string;
    issue?: {
        id: number;
        name: string;
        description_html: string | null;
        cover_image: string | null;
    };
    characters?: Array<{
        id: number;
        name: string;
        image_url: string | null;
    }>;
    sourceApiUrl?: string;
    error?: string;
};

function safeHtml(html: string | null | undefined): { __html: string } {
  return { __html: html ?? "<p>No description available.</p>" };
}

export default function Show(props: IssueProps) {
  const { issue, characters, sourceApiUrl, error, resourceId } = props;

  return (
    <>
      <Head title={issue?.name ? `${issue.name} (Issue)` : `Issue ${resourceId}`} />

      <div className="min-h-screen bg-slate-50">
        <div className="mx-auto max-w-5xl px-4 py-8 sm:px-6 lg:px-8">
          {/* Header */}
          <div className="mb-8">
            <h1 className="text-2xl font-semibold tracking-tight text-slate-900 sm:text-3xl">
              {issue?.name ?? `Issue ${resourceId}`}
            </h1>
            <p className="mt-1 text-sm text-slate-600">
              ComicVine issue resource: <span className="font-mono">{resourceId}</span>
            </p>
          </div>

          {/* Error state */}
          {error ? (
            <div className="rounded-xl border border-red-200 bg-red-50 p-4 text-red-800">
              <div className="font-medium">Couldn’t load this issue.</div>
              <div className="mt-1 text-sm">{error}</div>
            </div>
          ) : null}

          {/* Main content */}
          {!error && issue ? (
            <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
              {/* Cover */}
              <div className="lg:col-span-1">
                <div className="overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-sm">
                  {issue.cover_image ? (
                    <img
                      src={issue.cover_image}
                      alt={`${issue.name} cover`}
                      className="h-auto w-full object-cover"
                      loading="lazy"
                    />
                  ) : (
                    <div className="flex h-64 items-center justify-center bg-slate-100 text-sm text-slate-500">
                      No cover image available
                    </div>
                  )}
                </div>
              </div>

              {/* Description + Characters */}
              <div className="lg:col-span-2">
                {/* Description */}
                <section className="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
                  <h2 className="text-lg font-semibold text-slate-900">Description</h2>

                  {/* ComicVine description is HTML; render it */}
                  <div
                    className="mt-4 space-y-3 text-sm text-slate-700"
                    dangerouslySetInnerHTML={safeHtml(issue.description_html)}
                  />
                </section>

                {/* Characters */}
                <section className="mt-6 rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
                  <div className="flex items-baseline justify-between">
                    <h2 className="text-lg font-semibold text-slate-900">Characters</h2>
                    <span className="text-sm text-slate-600">
                      {characters?.length ?? 0} shown
                    </span>
                  </div>

                  {characters && characters.length > 0 ? (
                    <ul className="mt-4 grid grid-cols-2 gap-4 sm:grid-cols-3">
                      {characters.map((c) => (
                        <li
                          key={c.id}
                          className="group rounded-xl border border-slate-200 bg-slate-50 p-3 hover:bg-white"
                        >
                          <div className="flex items-center gap-3">
                            <div className="h-12 w-12 overflow-hidden rounded-lg bg-slate-200">
                              {c.image_url ? (
                                <img
                                  src={c.image_url}
                                  alt={c.name}
                                  className="h-full w-full object-cover"
                                  loading="lazy"
                                />
                              ) : (
                                <div className="flex h-full w-full items-center justify-center text-[10px] text-slate-600">
                                  No image
                                </div>
                              )}
                            </div>

                            <div className="min-w-0">
                              <div className="truncate text-sm font-medium text-slate-900">
                                {c.name}
                              </div>
                              <div className="text-xs text-slate-500">ID: {c.id}</div>
                            </div>
                          </div>
                        </li>
                      ))}
                    </ul>
                  ) : (
                    <div className="mt-4 rounded-xl bg-slate-50 p-4 text-sm text-slate-600">
                      No characters listed for this issue.
                    </div>
                  )}
                </section>

                {/* Source */}
                <section className="mt-6 rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
                  <h2 className="text-lg font-semibold text-slate-900">Source</h2>
                  <p className="mt-2 text-sm text-slate-700">
                    All the information on this page comes from{" "}
                    {sourceApiUrl ? (
                        <a
                        href={sourceApiUrl}
                        target="_blank"
                        rel="noreferrer noopener"
                        className="font-medium text-slate-900 underline decoration-slate-300 underline-offset-4 hover:decoration-slate-500"
                        title={sourceApiUrl} // hover shows the real URL
                        >
                        the ComicVine API
                        </a>
                    ) : (
                        "the ComicVine API"
                    )}
                    .
                 </p>
                </section>
              </div>
            </div>
          ) : null}
        </div>
      </div>
    </>
  );
}
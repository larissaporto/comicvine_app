import { describe, it, expect, vi } from "vitest";
import { render, screen } from "@testing-library/react";
import Show from "../../pages/Issues/Show";

// Mock Inertia Head so tests don't depend on Inertia internals
vi.mock("@inertiajs/react", () => ({
  Head: ({ title }: { title?: string }) => <title>{title}</title>,
}));

describe("Issues/Show", () => {
  it("renders issue title, resource id, description, characters and source link", () => {
    render(
      <Show
        resourceId="4000-36430"
        issue={{
          id: 36430,
          name: "The Underworld Rises Again",
          description_html: "<p>Test description</p>",
          cover_image: "https://img.example/cover.jpg",
        }}
        characters={[
          { id: 1807, name: "Superman", image_url: "https://img.example/superman.jpg" },
          { id: 1808, name: "Lois Lane", image_url: null },
        ]}
        sourceApiUrl="https://comicvine.gamespot.com/api/issue/4000-36430/"
      />
    );

    // Header
    expect(screen.getByRole("heading", { name: "The Underworld Rises Again" })).toBeInTheDocument();
    expect(screen.getByText("4000-36430")).toBeInTheDocument();

    // Cover
    expect(screen.getByAltText("The Underworld Rises Again cover")).toHaveAttribute(
      "src",
      "https://img.example/cover.jpg"
    );

    // Description HTML renders as text content
    expect(screen.getByText("Test description")).toBeInTheDocument();

    // Characters
    expect(screen.getByText("2 shown")).toBeInTheDocument();
    expect(screen.getByText("Superman")).toBeInTheDocument();
    expect(screen.getByText("Lois Lane")).toBeInTheDocument();

    // Character image present for Superman
    expect(screen.getByAltText("Superman")).toHaveAttribute("src", "https://img.example/superman.jpg");

    // Fallback for missing character image
    expect(screen.getByText("No image")).toBeInTheDocument();

    // Source link (text is "the ComicVine API")
    const link = screen.getByRole("link", { name: "the ComicVine API" });
    expect(link).toHaveAttribute("href", "https://comicvine.gamespot.com/api/issue/4000-36430/");
    expect(link).toHaveAttribute("target", "_blank");
  });

  it("renders error state and hides main content", () => {
    render(<Show resourceId="4000-36430" error="upstream failed" />);

    expect(screen.getByText("Couldn’t load this issue.")).toBeInTheDocument();
    expect(screen.getByText("upstream failed")).toBeInTheDocument();

    // Main sections should not appear
    expect(screen.queryByText("Description")).not.toBeInTheDocument();
    expect(screen.queryByText("Characters")).not.toBeInTheDocument();
    expect(screen.queryByText("Source")).not.toBeInTheDocument();
  });

  it("renders fallbacks when issue is missing", () => {
    render(<Show resourceId="4000-36430" />);

    // Title fallback
    expect(screen.getByRole("heading", { name: "Issue 4000-36430" })).toBeInTheDocument();

    // With no issue, main content is not shown
    expect(screen.queryByText("Description")).not.toBeInTheDocument();
  });

  it("shows 'No cover image available' when cover_image is null", () => {
    render(
      <Show
        resourceId="4000-36430"
        issue={{
          id: 36430,
          name: "The Underworld Rises Again",
          description_html: "<p>Test</p>",
          cover_image: null,
        }}
        characters={[]}
        sourceApiUrl="https://comicvine.gamespot.com/api/issue/4000-36430/"
      />
    );

    expect(screen.getByText("No cover image available")).toBeInTheDocument();
  });

  it("shows 'No characters listed' when characters is empty", () => {
    render(
      <Show
        resourceId="4000-36430"
        issue={{
          id: 36430,
          name: "The Underworld Rises Again",
          description_html: "<p>Test</p>",
          cover_image: null,
        }}
        characters={[]}
      />
    );

    expect(screen.getByText("0 shown")).toBeInTheDocument();
    expect(screen.getByText("No characters listed for this issue.")).toBeInTheDocument();
  });

  it("shows plain text when sourceApiUrl is missing", () => {
    render(
      <Show
        resourceId="4000-36430"
        issue={{
          id: 36430,
          name: "The Underworld Rises Again",
          description_html: "<p>Test</p>",
          cover_image: null,
        }}
        characters={[]}
        sourceApiUrl={undefined}
      />
    );

    // No link should exist
    expect(screen.queryByRole("link", { name: "the ComicVine API" })).not.toBeInTheDocument();
    expect(screen.getByText(/comes from/i)).toBeInTheDocument();
  });
});
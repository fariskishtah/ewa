"use client";

type Props = {
  page: number;
  pages: number;
  total: number;
  pageSize: number;
  onPrev: () => void;
  onNext: () => void;
};

export default function Pagination({
  page,
  pages,
  total,
  pageSize,
  onPrev,
  onNext,
}: Props) {
  return (
    <div className="pagination-wrap">
      <div className="small-muted">
        Total: {total} • Page {page} of {pages || 1} • Page size: {pageSize}
      </div>

      <div className="action-row">
        <button
          className="button button-secondary"
          onClick={onPrev}
          disabled={page <= 1}
        >
          Previous
        </button>

        <button
          className="button button-secondary"
          onClick={onNext}
          disabled={pages === 0 || page >= pages}
        >
          Next
        </button>
      </div>
    </div>
  );
}

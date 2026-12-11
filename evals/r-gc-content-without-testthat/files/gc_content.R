# GC content helpers, used to filter assembled contigs.

# Read a FASTA file into a named character vector (name -> sequence).
read_fasta <- function(path) {
  lines <- readLines(path)
  headers <- grep("^>", lines)
  starts <- headers + 1
  ends <- c(headers[-1] - 1, length(lines))
  seqs <- mapply(function(s, e) paste(lines[s:e], collapse = ""), starts, ends)
  names(seqs) <- sub("^>(\\S+).*", "\\1", lines[headers])
  seqs
}

# Fraction of G/C bases in a sequence. Case-insensitive; N (unknown) bases
# are ignored, i.e. not counted in the denominator.
gc_content <- function(seq) {
  bases <- strsplit(seq, "")[[1]]
  gc <- sum(bases %in% c("G", "C"))
  gc / length(bases)
}

# Keep contigs whose GC content is within [min_gc, max_gc].
filter_by_gc <- function(seqs, min_gc = 0.3, max_gc = 0.7) {
  gc <- vapply(seqs, gc_content, numeric(1))
  seqs[gc >= min_gc & gc <= max_gc]
}

"""Count normalization helpers for my RNA-seq project.

counts is a dict: sample name -> list of raw read counts, one per gene,
all lists in the same gene order.
"""
import math


def cpm(counts):
    """Counts per million for each sample."""
    out = {}
    for sample, values in counts.items():
        total = sum(values)
        out[sample] = [v / total * 1e6 for v in values]
    return out


def log_cpm(counts, prior=1):
    """log2(CPM + prior), so genes with zero counts stay finite."""
    out = {}
    for sample, values in cpm(counts).items():
        out[sample] = [math.log2(v) + prior if v > 0 else 0.0 for v in values]
    return out


def filter_low_counts(counts, genes, min_count=10, min_samples=2):
    """Keep genes with at least `min_count` reads in at least `min_samples` samples.

    Returns (filtered_counts, kept_genes).
    """
    samples = list(counts)
    keep = []
    for i, _ in enumerate(genes):
        n = sum(1 for s in samples if counts[s][i] > min_count)
        if n >= min_samples:
            keep.append(i)
    filtered = {s: [counts[s][i] for i in keep] for s in samples}
    return filtered, [genes[i] for i in keep]

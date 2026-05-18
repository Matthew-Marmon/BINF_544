# Matthew Marmon 1/28/2025
# function that uses biopython's pairwise2.align.globalds to calulate the score of two alignments
# imputs - sequence 1, sequence 2, match score, mismatch score, gap penalty
from Bio import pairwise2
def seq_globalalign_nwalign(seq1, seq2, match = 5, mismatch = -4, gap = -5):
    custom_mat = {('A','A') :match, ('A','C') :mismatch, ('A','G') :mismatch, ('A','T') :mismatch,
                 ('C','A') :mismatch, ('C','C') :match, ('C','G') :mismatch, ('C','T') :mismatch,
                 ('G','A') :mismatch, ('G','C') :mismatch, ('G','G') :match, ('G','T') :mismatch,
                 ('T','A') :mismatch, ('T','C') :mismatch, ('T','G') :mismatch, ('T','T') :match}
    custom_alignment = pairwise2.align.globalds(seq1, seq2, custom_mat, gap,gap)
    _, _, score, _, _ = custom_alignment[0]
    return score
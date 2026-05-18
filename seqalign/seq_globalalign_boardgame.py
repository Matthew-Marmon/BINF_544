#Matthew Marmon 1/28/2025
#Function that takes two sequences and returns the max alignment score
#imputs - sequence 1, sequence 2, match score, mismatch score, gap score
from seq_boardgame import seq_boardgame
import numpy as np
def seq_globalalign_boardgame(seq1, seq2, match = 5, mismatch = -4, gap = -5):
    R, C = len(seq1), len(seq2)
    mat = np.zeros((R+1,C+1), dtype=int)
    for i in range(R):
        for j in range(C):
            if seq1[i] == seq2[j]:
                mat[i,j] = match
            else:
                mat[i, j] = mismatch
    score = seq_boardgame(mat, gap)
    return score
## same function, significantly faster
def seq_globalalign_boardgame2(seq1, seq2, match = 5, mismatch = -4, gap = -5):
    R, C = len(seq1), len(seq2)
    mat = np.zeros((R+1,C+1))
    for i in range(R+1):
        mat[i,0] = gap*i
    for j in range(C+1):
        mat[0,j] = gap*j
    for i in range(1,R+1):
        for j in range(1, C+1):
            if seq1[i-1] == seq2[j-1]:
                mat[i,j] = max(
                    mat[i - 1, j] + gap,
                    mat[i, j - 1] + gap,
                    mat[i-1,j-1] + match)
            else:
                mat[i, j] = max(
                    mat[i - 1, j] + gap,
                    mat[i, j - 1] + gap,
                    mat[i - 1, j - 1] + mismatch)
    score = mat[R,C]
    return score
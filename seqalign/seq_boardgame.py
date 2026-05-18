#Author: Matthew Marmon 1/28/2025
# function that returns the optimal score for the board
# imputs - Board as a matrix, gap penilty as negative number
import numpy as np
def seq_boardgame(board, gap = -5):
    if isinstance(board, np.ndarray):
        board = board.tolist()
    if not board or not board[0]:
        score = 0
        return score
    R,C = len(board), len(board[0])

    options = []
    if R>=2:
        money1lessrow = seq_boardgame(board[:R-1],gap)
        options.append(money1lessrow+gap)
    if C>=2:
        money1lesscol = seq_boardgame([row[:C-1]for row in board],gap)
        options.append(money1lesscol+gap)
    if R>=2 and C>=2:
        money1lesscolandrow = seq_boardgame([row[:C-1] for row in board[:R-1]], gap)
        options.append(money1lesscolandrow + board[R-1][C-1])
    if not options:
        options.append(board[0][0])
    score = max(options)
    return score
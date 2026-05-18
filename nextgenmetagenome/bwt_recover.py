def bwt_recover(string):

    n = len(string)
    table = [""] * n  # Initialize empty table
    
    for _ in range(n):  
        # Prefix BWT characters to each row
        table = sorted([string[i] + table[i] for i in range(n)])
    
    # The row ending with "$" is the original string
    for row in table:
        if row.endswith('$'):
            return row[:-1]

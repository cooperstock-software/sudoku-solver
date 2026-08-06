// sudoku.c

#include "sudoku.h"
#include <stdlib.h>

// Force the compiler to drop to dense 4-byte stepping right here
#pragma pack(push, 4) 

static int g_size = 0;
static int g_cells = 0;

static unsigned int g_row_mask[9]; // Assuming a maximum size of 9x9
static unsigned int g_col_mask[9];
static unsigned int g_box_mask[9];

typedef struct {
    int row;
    int col;
    int box;
} Cell;

static Cell g_empty[81];
static int g_empty_count = 0;

static inline unsigned int bit(int d) {
    return 1u << (d - 1);
}

__declspec(dllexport) void __stdcall sudoku_init_config(int size)
{
    g_size = size;
    g_cells = size * size;
}

static void build_masks_and_empty_list(const __int32 *board)
{
    for (int i = 0; i < g_size; ++i) {
        g_row_mask[i] = 0;
        g_col_mask[i] = 0;
        g_box_mask[i] = 0;
    }

    g_empty_count = 0;

    for (int r = 0; r < g_size; ++r) {
        for (int c = 0; c < g_size; ++c) {
            int v = board[r * g_size + c];
            int box;
			if (g_size == 9) {
				box = (r / 3) * 3 + (c / 3);
			}
			else if (g_size == 6) {
				box = (r / 2) * 2 + (c / 3);
			}

            if (v > 0) {
                unsigned int b = bit(v);
                g_row_mask[r] |= b;
                g_col_mask[c] |= b;
                g_box_mask[box] |= b;
            } else {
                g_empty[g_empty_count].row = r;
                g_empty[g_empty_count].col = c;
                g_empty[g_empty_count].box = box;
                g_empty_count++;
            }
        }
    }
}

static int solve_recursive(__int32 *board, int idx)
{
    if (idx == g_empty_count)
        return 1;  // solved

    int row = g_empty[idx].row;
    int col = g_empty[idx].col;
    int box = g_empty[idx].box;

    for (int d = 1; d <= g_size; ++d) {
        unsigned int b = bit(d);

        if (!(g_row_mask[row] & b) &&
            !(g_col_mask[col] & b) &&
            !(g_box_mask[box] & b)) {

            board[row * g_size + col] = d;
            g_row_mask[row] |= b;
            g_col_mask[col] |= b;
            g_box_mask[box] |= b;

            if (solve_recursive(board, idx + 1))
                return 1;

            board[row * g_size + col] = 0;
            g_row_mask[row] &= ~b;
            g_col_mask[col] &= ~b;
            g_box_mask[box] &= ~b;
        }
    }

    return 0;
}

__declspec(dllexport) int __stdcall sudoku_solve(__int32 *board)
{
	if (g_size <= 0)
        return 0;

    /*
	if (board[0] != 0 || board[1] != 2) // TEMP TEST TO MATCH copy.sud
		return 0;
    */

    build_masks_and_empty_list(board);
    return solve_recursive(board, 0);
}

#pragma pack(pop) // Restore previous packing alignment
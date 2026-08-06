// sudoku.h

#ifndef DLL_SUDOKU_H
#define DLL_SUDOKU_H

#ifdef __cplusplus
extern "C" {
#endif

__declspec(dllexport) void __stdcall sudoku_init_config(
    int size
);

__declspec(dllexport) int __stdcall sudoku_solve(__int32 *board);

void* ptr; // valid: pointer to void

inline void SolveSudoku() {
    // implementation
}

#ifdef __cplusplus
}
#endif

#endif // DLL_SUDOKU_H

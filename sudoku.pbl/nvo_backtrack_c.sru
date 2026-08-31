forward
global type nvo_backtrack_c from nvo_backtrack_base
end type
type str_board from structure within nvo_backtrack_c
end type
end forward

type str_board from structure
	long		data[81]
end type

global type nvo_backtrack_c from nvo_backtrack_base
end type
global nvo_backtrack_c nvo_backtrack_c

type prototypes
// Initialize DLL configuration (size + box map)
FUNCTION long sudoku_init_config(long size) LIBRARY "sudoku.dll"

// Solve the puzzle in-place
FUNCTION long sudoku_solve(REF str_board strBoard) LIBRARY "sudoku.dll"
end prototypes

type variables

end variables

forward prototypes
public function boolean uf_do_all ()
private subroutine uf_fill_board (ref long alboard[81])
public subroutine uf_store_results (readonly long alboard[81])
end prototypes

public function boolean uf_do_all ();// Set up and do the backtracking, and put the results back into the board.
// Return TRUE for complete, FALSE (and a message) for failure.

long llResult

// ARGH: Have to declare this as a local variable here and pass it around. 
// Otherwise when we return from the C code sudoku_solve, it is unchanged, because apparently
//   instance variables in an NVO (which is how I originally declared it) are always passed to external
//   functions as copies!
str_board lstr_board

// send the size to the DLL
sudoku_init_config(iiRowsCols)

// set up the board linear array
uf_fill_board(REF lstr_board.data)

llResult = sudoku_solve(lstr_board)

IF llResult = 1 THEN
	uf_store_results(lstr_board.data)
   return TRUE
ELSE
   // unsolvable
 	MessageBox("Sudoku", "The possibly slower method was not successful.")
	return FALSE
END IF

end function

private subroutine uf_fill_board (ref long alboard[81]);// Fill the 1-based 1D array alBoard with the displayed values, 0 for empty

int row, col, i
string s
u_square_base lSquare

for row = 1 to iiRowsCols
	for col = 1 to iiRowsCols
		i++
		alBoard[i] = 0
		lSquare = iuSquares[row, col]
		if lSquare.ibResultVisible then
			s = Trim(lSquare.uf_result_text())
			if s > "" then
				alBoard[i] = Integer(s)
			end if
		end if
	next
next
			
end subroutine

public subroutine uf_store_results (readonly long alboard[81]);// Store back the results from the 1-based 1D array alBoard into our display

int row, col, i
u_square_base lSquare

for row = 1 to iiRowsCols
	for col = 1 to iiRowsCols
		i++
		lSquare = iuSquares[row, col]
		if NOT lSquare.ibResultVisible then
			lSquare.uf_set_result(String(alBoard[i]), SOLVED)
		end if
	next
next
			

end subroutine

on nvo_backtrack_c.create
call super::create
end on

on nvo_backtrack_c.destroy
call super::destroy
end on


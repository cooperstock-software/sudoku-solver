forward
global type nvo_backtrack_base from nonvisualobject
end type
end forward

global type nvo_backtrack_base from nonvisualobject
end type
global nvo_backtrack_base nvo_backtrack_base

type variables
// Base object for backtracking solutions

w_sudoku_base iw_sudoku
u_square_base iuSquares[9, 9]
int iiRowsCols
end variables

forward prototypes
public subroutine uf_init (readonly w_sudoku_base aw_sudoku)
public function boolean uf_do_all ()
end prototypes

public subroutine uf_init (readonly w_sudoku_base aw_sudoku);// Initialize with the main window; save other local variables

iw_sudoku = aw_sudoku
iuSquares = aw_sudoku.iuSquares
iiRowsCols = aw_sudoku.iiRowsCols
end subroutine

public function boolean uf_do_all ();// Set up and do the backtracking, and put the results back into the board.
// Return TRUE for complete, FALSE (and a message) for failure.

return TRUE
end function

on nvo_backtrack_base.create
call super::create
TriggerEvent( this, "constructor" )
end on

on nvo_backtrack_base.destroy
TriggerEvent( this, "destructor" )
call super::destroy
end on


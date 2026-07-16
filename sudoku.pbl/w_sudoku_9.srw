forward
global type w_sudoku_9 from w_sudoku_base
end type
end forward

global type w_sudoku_9 from w_sudoku_base
end type
global w_sudoku_9 w_sudoku_9

forward prototypes
public subroutine wf_rowcol_to_box (integer airow, integer aicol, ref integer aiboxnum, ref integer aiboxpos)
end prototypes

public subroutine wf_rowcol_to_box (integer airow, integer aicol, ref integer aiboxnum, ref integer aiboxpos);/* Convert a row and column number to a box number and box position - both values 1 to iiRowsCols.
 * Rules for this a 9x9 Sudoku:
 *    Box number 1 is the top-left iiRowsCols squares, box 2 is the top-centre iiRowsCols, box 3 is the top-right iiRowsCols, 
 *    box 4 is the middle-left iiRowsCols, etc.
 * Box position is the sequential position 1-iiRowsCols within the box.
 */

int liRowPart, liColPart

// first calc the box number from two parts
liRowPart = Int((aiRow + 2) / 3) // gives 1, 2 or 3 for top 3 rows, centre 3 rows, and bottom 3 rows respectively
liColPart   = Int((aiCol   + 2) / 3) // gives 1, 2 or 3 for left 3 columns, middle 3 columns, or right 3 columns respectively

aiBoxNum = (liRowPart - 1) * 3 + liColPart

// now calc the position within the box from two parts
liRowPart = (Mod(aiRow - 1, 3) + 1) * 3 - 2 // gives 1 for rows 1, 4 and 7, 4 for rows 2, 5 and 8, and 7 for rows 3, 6 and 9
liColPart   = (Mod(aiCol - 1, 3) + 1) // gives 1 for columns 1, 4 and 7, 2 for cols 2, 5 and 8, and 3 for cols 3, 6 and 9

aiBoxPos = liRowPart + (liColPart - 1)

end subroutine

on w_sudoku_9.create
call super::create
end on

on w_sudoku_9.destroy
call super::destroy
end on

event open;iiRowsCols = 9

wf_open()
end event

type cb_step from w_sudoku_base`cb_step within w_sudoku_9
end type

type cb_help from w_sudoku_base`cb_help within w_sudoku_9
end type

type cb_clear from w_sudoku_base`cb_clear within w_sudoku_9
end type

type cb_load from w_sudoku_base`cb_load within w_sudoku_9
end type

type cb_save from w_sudoku_base`cb_save within w_sudoku_9
end type

type cb_solve from w_sudoku_base`cb_solve within w_sudoku_9
end type

type cb_start from w_sudoku_base`cb_start within w_sudoku_9
end type

type r_1 from w_sudoku_base`r_1 within w_sudoku_9
end type

type ln_vert_thin_1 from w_sudoku_base`ln_vert_thin_1 within w_sudoku_9
end type

type ln_vert_thin_2 from w_sudoku_base`ln_vert_thin_2 within w_sudoku_9
end type

type ln_vert_thin_3 from w_sudoku_base`ln_vert_thin_3 within w_sudoku_9
end type

type ln_vert_thin_4 from w_sudoku_base`ln_vert_thin_4 within w_sudoku_9
end type

type ln_vert_thin_5 from w_sudoku_base`ln_vert_thin_5 within w_sudoku_9
end type

type ln_vert_thin_6 from w_sudoku_base`ln_vert_thin_6 within w_sudoku_9
end type

type ln_vert_thick_1 from w_sudoku_base`ln_vert_thick_1 within w_sudoku_9
end type

type ln_vert_thick_2 from w_sudoku_base`ln_vert_thick_2 within w_sudoku_9
end type

type ln_horiz_thin_1 from w_sudoku_base`ln_horiz_thin_1 within w_sudoku_9
end type

type ln_horiz_thin_2 from w_sudoku_base`ln_horiz_thin_2 within w_sudoku_9
end type

type ln_horiz_thick_1 from w_sudoku_base`ln_horiz_thick_1 within w_sudoku_9
end type

type ln_horiz_thin_3 from w_sudoku_base`ln_horiz_thin_3 within w_sudoku_9
end type

type ln_horiz_thin_4 from w_sudoku_base`ln_horiz_thin_4 within w_sudoku_9
end type

type ln_horiz_thick_2 from w_sudoku_base`ln_horiz_thick_2 within w_sudoku_9
end type

type ln_horiz_thin_5 from w_sudoku_base`ln_horiz_thin_5 within w_sudoku_9
end type

type ln_horiz_thin_6 from w_sudoku_base`ln_horiz_thin_6 within w_sudoku_9
end type


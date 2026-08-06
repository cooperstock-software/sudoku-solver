forward
global type w_sudoku_6 from w_sudoku_base
end type
end forward

global type w_sudoku_6 from w_sudoku_base
integer width = 1810
integer height = 1720
end type
global w_sudoku_6 w_sudoku_6

forward prototypes
public subroutine wf_rowcol_to_box (integer airow, integer aicol, ref integer aiboxnum, ref integer aiboxpos)
end prototypes

public subroutine wf_rowcol_to_box (integer airow, integer aicol, ref integer aiboxnum, ref integer aiboxpos);/* Convert a row and column number to a box number and box position - both values 1 to iiRowsCols.
 * Rules for this a 6x6 Sudoku:
 * When it's a 6x6 Sudoku:
 *     Box number 1 is top left 3 colums x top 2 rows, box 2 is the 3 columns to the right of that, box 3 is the left 3 columns
 *     and rows 4-5, etc.
 * Box position is the sequential position 1-iiRowsCols within the box.
 */

int liRowPart, liColPart

// first calc the box number from two parts
liRowPart = Int((aiRow + 1) / 2) // gives 1, 2 or 3 for top 2 rows, centre 2 rows, and bottom 2 rows respectively
liColPart   = Int((aiCol  + 2) / 3) // gives 1 or 2 for left 3 columns and right 3 columns respectively

aiBoxNum = (liRowPart - 1) * 2 + liColPart

// now calc the position within the box from two parts
liRowPart = (Mod(aiRow - 1, 2) + 1) * 3 - 2 // gives 1 for rows 1, 3 and 5, and 4 for rows 2, 4 and 6
liColPart   = (Mod(aiCol - 1, 3) + 1) // gives 1 for columns 1 and 4, 2 for cols 2 and 5, and 3 for cols 3 and 6

aiBoxPos = liRowPart + (liColPart - 1)

end subroutine

on w_sudoku_6.create
call super::create
end on

on w_sudoku_6.destroy
call super::destroy
end on

event open;iiRowsCols = 6

wf_open()
end event

type cb_step from w_sudoku_base`cb_step within w_sudoku_6
integer x = 759
integer y = 1312
end type

type cb_help from w_sudoku_base`cb_help within w_sudoku_6
integer x = 1422
integer y = 1472
end type

type cb_clear from w_sudoku_base`cb_clear within w_sudoku_6
integer x = 50
integer y = 1472
end type

type cb_load from w_sudoku_base`cb_load within w_sudoku_6
integer x = 1422
integer y = 1312
end type

type cb_save from w_sudoku_base`cb_save within w_sudoku_6
integer x = 1083
integer y = 1312
end type

type cb_solve from w_sudoku_base`cb_solve within w_sudoku_6
integer y = 1312
end type

type cb_start from w_sudoku_base`cb_start within w_sudoku_6
integer y = 1312
end type

type r_1 from w_sudoku_base`r_1 within w_sudoku_6
integer width = 1641
integer height = 1196
end type

type ln_vert_thin_1 from w_sudoku_base`ln_vert_thin_1 within w_sudoku_6
integer endy = 1224
end type

type ln_vert_thin_2 from w_sudoku_base`ln_vert_thin_2 within w_sudoku_6
integer endy = 1224
end type

type ln_vert_thin_3 from w_sudoku_base`ln_vert_thin_3 within w_sudoku_6
integer endy = 1224
end type

type ln_vert_thin_4 from w_sudoku_base`ln_vert_thin_4 within w_sudoku_6
integer endy = 1224
end type

type ln_vert_thin_5 from w_sudoku_base`ln_vert_thin_5 within w_sudoku_6
boolean visible = false
end type

type ln_vert_thin_6 from w_sudoku_base`ln_vert_thin_6 within w_sudoku_6
boolean visible = false
end type

type ln_vert_thick_1 from w_sudoku_base`ln_vert_thick_1 within w_sudoku_6
integer endy = 1224
end type

type ln_vert_thick_2 from w_sudoku_base`ln_vert_thick_2 within w_sudoku_6
integer endy = 1224
end type

type ln_horiz_thin_1 from w_sudoku_base`ln_horiz_thin_1 within w_sudoku_6
integer endx = 1682
end type

type ln_horiz_thin_2 from w_sudoku_base`ln_horiz_thin_2 within w_sudoku_6
integer linethickness = 6
integer endx = 1682
end type

type ln_horiz_thick_1 from w_sudoku_base`ln_horiz_thick_1 within w_sudoku_6
integer linethickness = 4
integer endx = 1678
end type

type ln_horiz_thin_3 from w_sudoku_base`ln_horiz_thin_3 within w_sudoku_6
integer linethickness = 6
integer endx = 1682
end type

type ln_horiz_thin_4 from w_sudoku_base`ln_horiz_thin_4 within w_sudoku_6
integer endx = 1682
end type

type ln_horiz_thick_2 from w_sudoku_base`ln_horiz_thick_2 within w_sudoku_6
boolean visible = false
end type

type ln_horiz_thin_5 from w_sudoku_base`ln_horiz_thin_5 within w_sudoku_6
boolean visible = false
end type

type ln_horiz_thin_6 from w_sudoku_base`ln_horiz_thin_6 within w_sudoku_6
boolean visible = false
end type

type cb_switch from w_sudoku_base`cb_switch within w_sudoku_6
integer x = 366
integer y = 1472
string text = "S&witch to 9x9 Sudoku"
end type

type cb_options from w_sudoku_base`cb_options within w_sudoku_6
integer x = 1083
integer y = 1472
end type


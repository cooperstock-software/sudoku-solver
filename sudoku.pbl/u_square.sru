forward
global type u_square from userobject
end type
type st_result from statictext within u_square
end type
type st_7 from statictext within u_square
end type
type st_8 from statictext within u_square
end type
type st_9 from statictext within u_square
end type
type st_4 from statictext within u_square
end type
type st_5 from statictext within u_square
end type
type st_6 from statictext within u_square
end type
type st_3 from statictext within u_square
end type
type st_2 from statictext within u_square
end type
type st_1 from statictext within u_square
end type
end forward

global type u_square from userobject
integer width = 265
integer height = 192
long backcolor = 67108864
string text = "none"
long tabtextcolor = 33554432
long picturemaskcolor = 536870912
event ue_bnclicked pbm_lbuttonclk
st_result st_result
st_7 st_7
st_8 st_8
st_9 st_9
st_4 st_4
st_5 st_5
st_6 st_6
st_3 st_3
st_2 st_2
st_1 st_1
end type
global u_square u_square

type variables
// This object represents one of the 9x9 or 6x6 squares of the puzzle, which can either be showing a result digit (or nothing)
//   or 6 or 9 little digits from 1-6 or 1-9. 
// Original puzzle result digits are bold, solved result digits are normal weight and italic.
// When showing the digits 1-6 or 1-9, ones considered to be possible for the square are bold, not possible ones are 
//    normal weight and italic.

int iiRowsCols // number of rows and columns in the puzzle, and number of possible digits in this square
w_sudoku_base iw_sudoku // parent window that owns this

boolean ibDigitsVisible
boolean ibResultVisible
boolean ibIsOriginal // is the result part of the original puzzle

int iiRow, iiCol // position of this square in the puzzle
int iiBox // the 3x3 box it is in, in the puzzle

int possibles[] // when doing backtrack solving, this stores the unsolved digits at the start of the process, 
							// so they can be restored when we have to backtrack
int possiblesIndex // index in the possibles of which one we have tried (0 at start of each backtracking pass)

StaticText istDigits[] // list of the 1-6 or 1-9 digit static text objects in order

// values for the abChangeOther 2nd arg to the uf_change* functions
constant boolean CHANGE_OTHER = TRUE
constant boolean NO_CHANGE_OTHER = FALSE

constant long ilButtonFace = 78567654
constant long ilWhite = RGB(255, 255, 255)

end variables

forward prototypes
public subroutine uf_hide_digits ()
public subroutine uf_change_digits_visibility (boolean abvisible, boolean abchangeother)
public subroutine uf_show_digits ()
public subroutine uf_change_result_visibility (boolean abvisible, boolean abchangeother)
public subroutine uf_hide_result ()
public subroutine uf_show_result ()
public subroutine uf_set_result (string asresult, boolean abisoriginal)
public subroutine uf_click (string asdigit)
public subroutine uf_clear_all ()
public subroutine uf_doubleclick (string asdigit)
public function string uf_save_value ()
public subroutine uf_reset_color ()
public subroutine uf_record_possibles ()
public subroutine uf_reset_possibles ()
public function boolean uf_is_possible (integer aidigit)
public function boolean uf_is_result_original ()
public subroutine uf_set_possible (integer aidigit, boolean abpossible)
public subroutine uf_set_result_original (boolean aboriginal)
public function boolean uf_is_unsolvable ()
public subroutine uf_initialize (integer airowscols, readonly w_sudoku_base aw_sudoku)
end prototypes

event ue_bnclicked;// Handle a single click on this square; tell the window which square was clicked

iw_sudoku.wf_clear_selection()

iw_sudoku.iiClickedRow = iiRow
iw_sudoku.iiClickedCol  = iiCol

this.backColor = 12639424 // Mint
this.SetFocus()
end event

public subroutine uf_hide_digits ();// make the iiRowsCols small digits invisible

uf_change_digits_visibility(FALSE, CHANGE_OTHER)
end subroutine

public subroutine uf_change_digits_visibility (boolean abvisible, boolean abchangeother);// Flip the visibility and enabled status of the iiRowsCols small digits to abVisible.
// If abChangeOther is TRUE, also flip the status of the result digit to be NOT abVisible.

StaticText lSt
int i

for i = 1 to iiRowsCols
	iStDigits[i].Visible = abVisible
	iStDigits[i].Enabled = abVisible
next


ibDigitsVisible = abVisible

if abChangeOther then uf_change_result_visibility(NOT abVisible, NO_CHANGE_OTHER)

end subroutine

public subroutine uf_show_digits ();// make the iiRowsCols small digits visible and the result invisible

uf_change_digits_visibility(TRUE, CHANGE_OTHER)
end subroutine

public subroutine uf_change_result_visibility (boolean abvisible, boolean abchangeother);// Flip the visibility and enabled status of the result digit to abVisible.
// If abChangeOther is TRUE, also flip the status of the 1-iiRowsCols digits to be NOT abVisible.

st_result.Visible = abVisible
st_result.Enabled = abVisible

ibResultVisible = abVisible

if ibDigitsVisible = abVisible and abChangeOther then uf_change_digits_visibility(NOT abVisible, NO_CHANGE_OTHER)

end subroutine

public subroutine uf_hide_result ();// make the result digit invisible

uf_change_result_visibility(FALSE, CHANGE_OTHER)
end subroutine

public subroutine uf_show_result ();// make the result digit visible and the iiRowsCols small digits invisible

uf_change_result_visibility(TRUE, CHANGE_OTHER)
end subroutine

public subroutine uf_set_result (string asresult, boolean abisoriginal);// Set the result to be displayed, with the value abResult.
// If abIsOriginal is TRUE (value ORIGINAL), it's part of the original entered puzzle. If FALSE (value SOLVED) it's not.

if not ibResultVisible then uf_show_result()

uf_set_result_original(abIsOriginal and asResult > "")
st_result.Text = asResult

if asResult = "" and iw_sudoku.ibStarted then uf_show_digits()

if asResult > "" then iw_sudoku.wf_bubble_result(iiRow, iiCol, asResult)

end subroutine

public subroutine uf_click (string asdigit);// Handle a single-click on one of the 1-iiRowsCols digits (asDigit).
// If it's currently a possibility(bold) make it show as not possible.
// If it's not a possibility, make it possible (if it's allowed!).
// Also select the square.

int liDigit
boolean lbPossible

liDigit = Integer(asDigit)
lbPossible = uf_is_possible(liDigit)

if NOT lbPossible then
	if NOT iw_sudoku.wf_check_allowed_result(iiRow, iiCol, asDigit, VERBOSE) then
		// can't make it possible!
		goto CLICK_SQUARE
	end if
end if

uf_set_possible(liDigit, NOT lbPossible)

CLICK_SQUARE:
TriggerEvent("ue_bnclicked")
end subroutine

public subroutine uf_clear_all ();// Clear everything in this square, leaving both parts not visible, the 1-iiRowsCols digits possible, and the result original

int i
int empty[]

// clear stuff used in backtracking
possibles = empty
possiblesIndex = 0

if ibDigitsVisible then uf_change_digits_visibility(FALSE, NO_CHANGE_OTHER)
if ibResultVisible then uf_change_result_visibility(FALSE, NO_CHANGE_OTHER)

for i = 1 to iiRowsCols
	uf_set_possible(i, POSSIBLE)
next

// same for the result
uf_set_result_original(ORIGINAL)

end subroutine

public subroutine uf_doubleclick (string asdigit);// Handle a double-click on one of the 1-iiRowsCols digits (asDigit).
// If it's allowed in that square, switch to it as a (non-bold) result.
// Also select this square.

int liDigit

liDigit = Integer(asDigit)

if iw_sudoku.wf_check_allowed_result(iiRow, iiCol, asDigit, VERBOSE) then
	uf_set_result(asDigit, SOLVED)
end if

TriggerEvent("ue_bnclicked")

end subroutine

public function string uf_save_value ();// Return a value for saving from this square, which is three spaces if it doesn't have a result digit in it,
// or the result digit 3 times, if it's bold (an original puzzle digit), or the result digit surrounded by two spaces if not.

if NOT ibResultVisible then return "   "

string s

s = st_result.text

if uf_is_result_original() then
	return Fill(s, 3)
else
	return " " + s + " "
end if

end function

public subroutine uf_reset_color ();// Reset the colour of this square to its default setting, based on what box it is in

long llColor
boolean ibWhite

if iiRowsCols = 9 then
	ibWhite = (Mod(iiBox, 2) = 1)
else
	ibWhite = (iiBox = 1 or iiBox = 4 or iiBox = 5) // bit weird in 6x6 puzzle!
end if
if ibWhite then
	llColor = ilWhite
else
	llColor = ilButtonFace
end if
if backColor <> llColor then backColor = llColor

end subroutine

public subroutine uf_record_possibles ();// Record the still possible digits in this square in our possibles array (for the backtracking algorithm).

int i, j, empty[]

possibles = empty

for i = 1 to iiRowsCols
	if uf_is_possible(i) then
		j++
		possibles[j] = i
	end if
next

end subroutine

public subroutine uf_reset_possibles ();// Reset the possibles in this square from the possibles array, so we can start over on its options

int i

for i = 1 to UpperBound(possibles)
	uf_set_possible(possibles[i], POSSIBLE)
next

possiblesIndex = 0
end subroutine

public function boolean uf_is_possible (integer aidigit);// Return whether or not the digit aiDigit is still possible in this square

return iStDigits[aiDigit].Weight = 700
end function

public function boolean uf_is_result_original ();// Return whether or not the displayed result value is an original puzzle value (as opposed to a solved one)

return st_result.Weight = 700
end function

public subroutine uf_set_possible (integer aidigit, boolean abpossible);// Set the digit in the small 1-iiRowsCols digits as possible (if abPossible is TRUE or POSSIBLE) or impossible (if FALSE or IMPOSSIBLE), 
// by changing itsbold and italic settings

int liWeight

if abPossible then 
	liWeight = 700
else
	liWeight = 400
end if

iStDigits[aiDigit].Weight = liWeight
iStDigits[aiDigit].Italic = NOT abPossible
end subroutine

public subroutine uf_set_result_original (boolean aboriginal);// Set whether the result is an original puzzle value (if abOriginal is TRUE or ORIGINAL) or a solved one (FALSE or SOLVED), 
// by changing its bold and italic settings

int liWeight

if abOriginal then 
	liWeight = 700
else
	liWeight = 400
end if

st_result.Weight = liWeight
ibIsOriginal = abOriginal

end subroutine

public function boolean uf_is_unsolvable ();// Return TRUE if this square is unsolvable (no possibles), FALSE otherwise.
// Since this is only used when doing the backtrack solving, we only check the recorded possibles in the square.

int i

for i = 1 to UpperBound(possibles)
	if uf_is_possible(possibles[i]) then return FALSE
next

return TRUE

end function

public subroutine uf_initialize (integer airowscols, readonly w_sudoku_base aw_sudoku);// Initialization and construction

iiRowsCols = aiRowsCols // will either be 6 or 9
iw_sudoku = aw_sudoku

// make the array of the iiRowsCols digit controls, for easy indexed access
iStDigits[1] = st_1
iStDigits[2] = st_2
iStDigits[3] = st_3
iStDigits[4] = st_4
iStDigits[5] = st_5
iStDigits[6] = st_6

if iiRowsCols = 9 then
	iStDigits[7] = st_7
	iStDigits[8] = st_8
	iStDigits[9] = st_9
end if
end subroutine

on u_square.create
this.st_result=create st_result
this.st_7=create st_7
this.st_8=create st_8
this.st_9=create st_9
this.st_4=create st_4
this.st_5=create st_5
this.st_6=create st_6
this.st_3=create st_3
this.st_2=create st_2
this.st_1=create st_1
this.Control[]={this.st_result,&
this.st_7,&
this.st_8,&
this.st_9,&
this.st_4,&
this.st_5,&
this.st_6,&
this.st_3,&
this.st_2,&
this.st_1}
end on

on u_square.destroy
destroy(this.st_result)
destroy(this.st_7)
destroy(this.st_8)
destroy(this.st_9)
destroy(this.st_4)
destroy(this.st_5)
destroy(this.st_6)
destroy(this.st_3)
destroy(this.st_2)
destroy(this.st_1)
end on

type st_result from statictext within u_square
boolean visible = false
integer x = 87
integer y = 24
integer width = 123
integer height = 136
integer textsize = -22
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 553648127
string text = "1"
boolean focusrectangle = false
end type

event clicked;Parent.TriggerEvent("ue_bnclicked")
end event

event doubleclicked;// On a double-click on the result digit, if it's not part of the original puzzle (not bold), go back to the 1-iiRowsCols digits.
// Don't show any disallowed digits as bold (but leave non-bold ones from before as non-bold).

if uf_is_result_original() then return

int i

this.Text = ""
uf_show_digits()

for i = 1 to iiRowsCols
	if uf_is_possible(i) then
		if NOT iw_sudoku.wf_check_allowed_result(iiRow, iiCol, String(i), SILENT) then
			uf_set_possible(i, IMPOSSIBLE)
		end if
	end if
next

end event

type st_7 from statictext within u_square
boolean visible = false
integer x = 27
integer y = 128
integer width = 50
integer height = 52
integer textsize = -10
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 553648127
boolean enabled = false
string text = "7"
boolean focusrectangle = false
end type

event clicked;uf_click(this.Text)

end event

event doubleclicked;uf_doubleclick(this.Text)

end event

type st_8 from statictext within u_square
boolean visible = false
integer x = 110
integer y = 128
integer width = 50
integer height = 52
integer textsize = -10
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 553648127
boolean enabled = false
string text = "8"
boolean focusrectangle = false
end type

event clicked;uf_click(this.Text)

end event

event doubleclicked;uf_doubleclick(this.Text)

end event

type st_9 from statictext within u_square
boolean visible = false
integer x = 187
integer y = 128
integer width = 50
integer height = 52
integer textsize = -10
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 553648127
boolean enabled = false
string text = "9"
boolean focusrectangle = false
end type

event clicked;uf_click(this.Text)

end event

event doubleclicked;uf_doubleclick(this.Text)

end event

type st_4 from statictext within u_square
boolean visible = false
integer x = 27
integer y = 64
integer width = 50
integer height = 52
integer textsize = -10
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 553648127
boolean enabled = false
string text = "4"
boolean focusrectangle = false
end type

event clicked;uf_click(this.Text)

end event

event doubleclicked;uf_doubleclick(this.Text)

end event

type st_5 from statictext within u_square
boolean visible = false
integer x = 110
integer y = 64
integer width = 50
integer height = 52
integer textsize = -10
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 553648127
boolean enabled = false
string text = "5"
boolean focusrectangle = false
end type

event clicked;uf_click(this.Text)

end event

event doubleclicked;uf_doubleclick(this.Text)

end event

type st_6 from statictext within u_square
boolean visible = false
integer x = 187
integer y = 64
integer width = 50
integer height = 52
integer textsize = -10
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 553648127
boolean enabled = false
string text = "6"
boolean focusrectangle = false
end type

event clicked;uf_click(this.Text)

end event

event doubleclicked;uf_doubleclick(this.Text)

end event

type st_3 from statictext within u_square
boolean visible = false
integer x = 187
integer width = 50
integer height = 52
integer textsize = -10
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 553648127
boolean enabled = false
string text = "3"
boolean focusrectangle = false
end type

event clicked;uf_click(this.Text)

end event

event doubleclicked;uf_doubleclick(this.Text)

end event

type st_2 from statictext within u_square
boolean visible = false
integer x = 110
integer width = 50
integer height = 52
integer textsize = -10
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 553648127
boolean enabled = false
string text = "2"
boolean focusrectangle = false
end type

event clicked;uf_click(this.Text)

end event

event doubleclicked;uf_doubleclick(this.Text)

end event

type st_1 from statictext within u_square
boolean visible = false
integer x = 27
integer width = 41
integer height = 52
integer textsize = -10
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 553648127
boolean enabled = false
string text = "1"
boolean focusrectangle = false
end type

event clicked;uf_click(this.Text)

end event

event doubleclicked;uf_doubleclick(this.Text)

end event


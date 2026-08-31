forward
global type u_square_base from userobject
end type
end forward

global type u_square_base from userobject
integer width = 265
integer height = 192
long backcolor = 67108864
string text = "none"
long tabtextcolor = 33554432
long picturemaskcolor = 536870912
event ue_bnclicked pbm_lbuttonclk
end type
global u_square_base u_square_base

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

// this will be different in each inheritor! StaticText istDigits[] // list of the 1-6 or 1-9 digit static text objects in order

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
public function boolean uf_is_possible (integer aidigit)
public function boolean uf_is_result_original ()
public subroutine uf_set_possible (integer aidigit, boolean abpossible)
public subroutine uf_set_result_original (boolean aboriginal)
public subroutine uf_initialize (integer airowscols, readonly w_sudoku_base aw_sudoku)
public function string uf_result_text ()
protected function long uf_calc_color ()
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

/* IMPLEMENT IN INHERITOR

StaticText lSt
int i

if gbShowSmallDigits then
	for i = 1 to iiRowsCols
		iStDigits[i].Visible = abVisible
		iStDigits[i].Enabled = abVisible
	next
end if
*/

ibDigitsVisible = abVisible

if abChangeOther then uf_change_result_visibility(NOT abVisible, NO_CHANGE_OTHER)

end subroutine

public subroutine uf_show_digits ();// make the iiRowsCols small digits visible and the result invisible

uf_change_digits_visibility(TRUE, CHANGE_OTHER)
end subroutine

public subroutine uf_change_result_visibility (boolean abvisible, boolean abchangeother);// Flip the visibility and enabled status of the result digit to abVisible.
// If abChangeOther is TRUE, also flip the status of the 1-iiRowsCols digits to be NOT abVisible.

/* IMPLEMENT IN INHERITOR
st_result.Visible = abVisible
st_result.Enabled = abVisible
*/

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

/* IMPLEMENT IN INHERITOR
if not ibResultVisible then uf_show_result()

uf_set_result_original(abIsOriginal and asResult > "")
st_result.Text = asResult

if asResult = "" and iw_sudoku.ibStarted then uf_show_digits()

if asResult > "" then iw_sudoku.wf_bubble_result(iiRow, iiCol, asResult)
*/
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

/* IMPLEMENT IN INHERITOR
if NOT ibResultVisible then return "   "

string s

s = st_result.text

if uf_is_result_original() then
	return Fill(s, 3)
else
	return " " + s + " "
end if
*/

return "" // default to make it compile
end function

public subroutine uf_reset_color ();// Reset the colour of this square to its default setting, based on what box it is in

long llColor
boolean ibWhite

/* IMPLEMENT IN INHERITOR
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
*/
end subroutine

public function boolean uf_is_possible (integer aidigit);// Return whether or not the digit aiDigit is still possible in this square

/* IMPLEMENT IN INHERITOR
if gbShowSmallDigits then
	return iStDigits[aiDigit].Weight = 700
else
	return iStDigits[aiDigit].Tag = "Y"
end if
*/

return TRUE // default to make it compile
end function

public function boolean uf_is_result_original ();// Return whether or not the displayed result value is an original puzzle value (as opposed to a solved one)

/* IMPLEMENT IN INHERITOR
return st_result.Weight = 700
*/
return TRUE // default to make it compile
end function

public subroutine uf_set_possible (integer aidigit, boolean abpossible);// Set the digit in the small 1-iiRowsCols digits as possible (if abPossible is TRUE or POSSIBLE) or impossible (if FALSE or IMPOSSIBLE), 
// by changing itsbold and italic settings

/* IMPLEMENT IN INHERITOR
int liWeight

if NOT gbShowSmallDigits then
	String lsTag = "N"
	if abPossible then lsTag = "Y"
	iStDigits[aiDigit].Tag = lsTag
	return
end if

if abPossible then 
	liWeight = 700
else
	liWeight = 400
end if

iStDigits[aiDigit].Weight = liWeight
iStDigits[aiDigit].Italic = NOT abPossible
*/
end subroutine

public subroutine uf_set_result_original (boolean aboriginal);// Set whether the result is an original puzzle value (if abOriginal is TRUE or ORIGINAL) or a solved one (FALSE or SOLVED), 
// by changing its bold and italic settings

/* IMPLEMENT IN INHERITOR
int liWeight

if abOriginal then 
	liWeight = 700
else
	liWeight = 400
end if

st_result.Weight = liWeight
ibIsOriginal = abOriginal
*/
end subroutine

public subroutine uf_initialize (integer airowscols, readonly w_sudoku_base aw_sudoku);// Initialization and construction

iiRowsCols = aiRowsCols // will either be 6 or 9
iw_sudoku = aw_sudoku

/* IMPLEMENT IN INHERITOR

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

int i

for i = 1 to iiRowsCols
	iStDigits[i].Tag = "Y" // "Y" means possible, "N" means not possible - start assuming possible
next
*/
end subroutine

public function string uf_result_text ();// Just return the text in st_result

/* IMPLEMENT IN INHERITOR
return st_result.Text
*/

return "" // default to make it compile
end function

protected function long uf_calc_color ();// Calculate and return the desired color of a square in the puzzle

boolean ibWhite

if iiRowsCols = 9 then
	ibWhite = (Mod(iiBox, 2) = 1)
else
	ibWhite = (iiBox = 1 or iiBox = 4 or iiBox = 5) // bit weird in 6x6 puzzle!
end if

if ibWhite then
	return ilWhite
else
	return ilButtonFace
end if

end function

on u_square_base.create
end on

on u_square_base.destroy
end on


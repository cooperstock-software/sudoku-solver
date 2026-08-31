forward
global type u_square_dw from u_square_base
end type
type dw_1 from datawindow within u_square_dw
end type
end forward

global type u_square_dw from u_square_base
dw_1 dw_1
end type
global u_square_dw u_square_dw

type variables
DWObject idwo // the datawindow itself

DWObject istDigits[] // list of the 1-6 or 1-9 digit static text objects in order
end variables

forward prototypes
public subroutine uf_initialize (integer airowscols, readonly w_sudoku_base aw_sudoku)
public subroutine uf_change_digits_visibility (boolean abvisible, boolean abchangeother)
public subroutine uf_hide_digits ()
public subroutine uf_change_result_visibility (boolean abvisible, boolean abchangeother)
public subroutine uf_hide_result ()
public subroutine uf_show_digits ()
public subroutine uf_show_result ()
public subroutine uf_doubleclick (string asdigit)
public subroutine uf_click (string asdigit)
public subroutine uf_clear_all ()
public subroutine uf_reset_color ()
public function string uf_save_value ()
public function boolean uf_is_possible (integer aidigit)
public function boolean uf_is_result_original ()
public subroutine uf_set_possible (integer aidigit, boolean abpossible)
public subroutine uf_set_result (string asresult, boolean abisoriginal)
public subroutine uf_set_result_original (boolean aboriginal)
public function string uf_result_text ()
end prototypes

public subroutine uf_initialize (integer airowscols, readonly w_sudoku_base aw_sudoku);// Initialization and construction

super::uf_initialize(aiRowsCols, aw_sudoku) // base settings

idwo = dw_1.Object
dw_1.InsertRow(0)

// make the array of the iiRowsCols digit controls, for easy indexed access
iStDigits[1] = idwo.st_1
iStDigits[2] = idwo.st_2
iStDigits[3] = idwo.st_3
iStDigits[4] = idwo.st_4
iStDigits[5] = idwo.st_5
iStDigits[6] = idwo.st_6

if iiRowsCols = 9 then
	iStDigits[7] = idwo.st_7
	iStDigits[8] = idwo.st_8
	iStDigits[9] = idwo.st_9
end if

int i

for i = 1 to iiRowsCols
	iStDigits[i].Tag = "Y"
	// dw_1.Modify("st_" + String(i) + ".Tag = 'Y'") // "Y" means possible, "N" means not possible - start assuming possible
next

end subroutine

public subroutine uf_change_digits_visibility (boolean abvisible, boolean abchangeother);// Flip the visibility and enabled status of the iiRowsCols small digits to abVisible.
// If abChangeOther is TRUE, also flip the status of the result digit to be NOT abVisible.

int i

if gbShowSmallDigits then
	for i = 1 to iiRowsCols
		iStDigits[i].Visible = gf_bool_to_01(abVisible)
		// dw_1.Modify("st_" + String(i) + ".Visible = " + String(gf_bool_to_01(abVisible)))
		// set the object's Enabled property to abVisible // don't think this is relevant with the DW
	next
end if

super::uf_change_digits_visibility(abVisible, abChangeOther) // do common part

end subroutine

public subroutine uf_hide_digits ();// make the iiRowsCols small digits invisible

super::uf_hide_digits()
end subroutine

public subroutine uf_change_result_visibility (boolean abvisible, boolean abchangeother);// Flip the visibility and enabled status of the result digit to abVisible.
// If abChangeOther is TRUE, also flip the status of the 1-iiRowsCols digits to be NOT abVisible.

idwo.st_result.Visible = gf_bool_to_01(abVisible)
// st_result.Enabled = abVisible // don't think this is relevant for DWObjects

super::uf_change_result_visibility(abVisible, abChangeOther) // do common parts

end subroutine

public subroutine uf_hide_result ();// make the result digit invisible

super::uf_hide_result()
end subroutine

public subroutine uf_show_digits ();// make the iiRowsCols small digits visible and the result invisible

super::uf_show_digits()
end subroutine

public subroutine uf_show_result ();// make the result digit visible and the iiRowsCols small digits invisible

super::uf_show_result()
end subroutine

public subroutine uf_doubleclick (string asdigit);// Handle a double-click on one of the 1-iiRowsCols digits (asDigit).
// If it's allowed in that square, switch to it as a (non-bold) result.
// Also select this square.

super::uf_doubleclick(asDigit)
end subroutine

public subroutine uf_click (string asdigit);// Handle a single-click on one of the 1-iiRowsCols digits (asDigit).
// If it's currently a possibility(bold) make it show as not possible.
// If it's not a possibility, make it possible (if it's allowed!).
// Also select the square.

super::uf_click(asDigit)
end subroutine

public subroutine uf_clear_all ();// Clear everything in this square, leaving both parts not visible, the 1-iiRowsCols digits possible, and the result original

super::uf_clear_all()
end subroutine

public subroutine uf_reset_color ();// Reset the colour of this square to its default setting, based on what box it is in

string lsColor

lsColor = String(uf_calc_color())

if idwo.DataWindow.Color <> lsColor then idwo.DataWindow.Color = lsColor

end subroutine

public function string uf_save_value ();// Return a value for saving from this square, which is three spaces if it doesn't have a result digit in it,
// or the result digit 3 times, if it's bold (an original puzzle digit), or the result digit surrounded by two spaces if not.

if NOT ibResultVisible then return "   "

string s

s = idwo.st_result.text

if uf_is_result_original() then
	return Fill(s, 3)
else
	return " " + s + " "
end if

end function

public function boolean uf_is_possible (integer aidigit);// Return whether or not the digit aiDigit is still possible in this square

if gbShowSmallDigits then
	return iStDigits[aiDigit].Font.Weight = "700"
	// return dw_1.Describe("st_" + String(aiDigit) + ".Font.Weight") = "700"
else
	return iStDigits[aiDigit].Tag = "Y"
	// return dw_1.Describe("st_" + String(aiDigit) + ".Tag") = "Y"
end if

end function

public function boolean uf_is_result_original ();// Return whether or not the displayed result value is an original puzzle value (as opposed to a solved one)

return idwo.st_result.Font.Weight = 700

end function

public subroutine uf_set_possible (integer aidigit, boolean abpossible);// Set the digit in the small 1-iiRowsCols digits as possible (if abPossible is TRUE or POSSIBLE) or impossible (if FALSE or IMPOSSIBLE), 
// by changing itsbold and italic settings

int liWeight

if NOT gbShowSmallDigits then
	String lsTag = "N"
	if abPossible then lsTag = "Y"
	iStDigits[aiDigit].Tag = lsTag
	// dw_1.Modify("st_" + String(aiDigit) + ".Tag = '" + lsTag + "'")
	return
end if

if abPossible then 
	liWeight = 700
else
	liWeight = 400
end if

iStDigits[aiDigit].Font.Weight = liWeight
iStDigits[aiDigit].Font.Italic = gf_bool_to_01(NOT abPossible)
//dw_1.Modify("st_" + String(aiDigit) + ".Font.Weight = " + String(liWeight))
//dw_1.Modify("st_" + String(aiDigit) + ".Font.Italic = " + String(gf_bool_to_01(NOT abPossible)))

end subroutine

public subroutine uf_set_result (string asresult, boolean abisoriginal);// Set the result to be displayed, with the value abResult.
// If abIsOriginal is TRUE (value ORIGINAL), it's part of the original entered puzzle. If FALSE (value SOLVED) it's not.

if not ibResultVisible then uf_show_result()

uf_set_result_original(abIsOriginal and asResult > "")
idwo.st_result.Text = asResult

if asResult = "" and iw_sudoku.ibStarted then uf_show_digits()

if asResult > "" then iw_sudoku.wf_bubble_result(iiRow, iiCol, asResult)

end subroutine

public subroutine uf_set_result_original (boolean aboriginal);// Set whether the result is an original puzzle value (if abOriginal is TRUE or ORIGINAL) or a solved one (FALSE or SOLVED), 
// by changing its bold and italic settings

int liWeight

if abOriginal then 
	liWeight = 700
else
	liWeight = 400
end if

idwo.st_result.Font.Weight = liWeight
ibIsOriginal = abOriginal

end subroutine

public function string uf_result_text ();// Just return the text in st_result

return idwo.st_result.Text

end function

on u_square_dw.create
int iCurrent
call super::create
this.dw_1=create dw_1
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=this.dw_1
end on

on u_square_dw.destroy
call super::destroy
destroy(this.dw_1)
end on

event ue_bnclicked;// Handle a single click on this square; tell the window which square was clicked

iw_sudoku.wf_clear_selection()

iw_sudoku.iiClickedRow = iiRow
iw_sudoku.iiClickedCol  = iiCol

idwo.DataWindow.Color = 12639424 // Mint
this.SetFocus()
end event

type dw_1 from datawindow within u_square_dw
integer width = 265
integer height = 192
integer taborder = 10
string title = "none"
string dataobject = "dw_square"
boolean border = false
borderstyle borderstyle = stylelowered!
end type

event clicked;// Handle a click on st_result or one of the ist_digits digits

if dwo.Type = "text" then
	if dwo.Tag = "RESULT" then
		Parent.TriggerEvent("ue_bnclicked")
	else
		uf_click(dwo.Text)
	end if
end if


end event

event doubleclicked;// Handle a doubleclick on st_result or one of the ist_digits digits

if dwo.Type = "text" then
	if dwo.Tag = "RESULT" then
		goto DO_RESULT
	else
		uf_doubleclick(dwo.Text)
	end if
end if

return // either handled, or text object not clicked on, or did goto label below

DO_RESULT:
// On a double-click on the result digit, if it's not part of the original puzzle (not bold), go back to the 1-iiRowsCols digits.
// Don't show any disallowed digits as bold (but leave non-bold ones from before as non-bold).

if uf_is_result_original() then return

int i

idwo.st_result.Text = ""
uf_show_digits()

for i = 1 to iiRowsCols
	if uf_is_possible(i) then
		if NOT iw_sudoku.wf_check_allowed_result(iiRow, iiCol, String(i), SILENT) then
			uf_set_possible(i, IMPOSSIBLE)
		end if
	end if
next

end event


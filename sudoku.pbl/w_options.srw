forward
global type w_options from window
end type
type cbx_show_attempts from checkbox within w_options
end type
type cbx_use_c from checkbox within w_options
end type
type cbx_show_small_digits from checkbox within w_options
end type
type rb_only_backtrack from radiobutton within w_options
end type
type rb_simple_auto_backtrack from radiobutton within w_options
end type
type rb_simple_prompt_backtrack from radiobutton within w_options
end type
type cbx_report_duration from checkbox within w_options
end type
type cb_cancel from commandbutton within w_options
end type
type cb_save from commandbutton within w_options
end type
type cbx_sleeps from checkbox within w_options
end type
type gb_1 from groupbox within w_options
end type
end forward

global type w_options from window
integer width = 2455
integer height = 1324
boolean titlebar = true
string title = "Options"
boolean controlmenu = true
windowtype windowtype = response!
long backcolor = 67108864
string icon = "AppIcon!"
boolean center = true
cbx_show_attempts cbx_show_attempts
cbx_use_c cbx_use_c
cbx_show_small_digits cbx_show_small_digits
rb_only_backtrack rb_only_backtrack
rb_simple_auto_backtrack rb_simple_auto_backtrack
rb_simple_prompt_backtrack rb_simple_prompt_backtrack
cbx_report_duration cbx_report_duration
cb_cancel cb_cancel
cb_save cb_save
cbx_sleeps cbx_sleeps
gb_1 gb_1
end type
global w_options w_options

type variables
boolean ibCloseOK
end variables

on w_options.create
this.cbx_show_attempts=create cbx_show_attempts
this.cbx_use_c=create cbx_use_c
this.cbx_show_small_digits=create cbx_show_small_digits
this.rb_only_backtrack=create rb_only_backtrack
this.rb_simple_auto_backtrack=create rb_simple_auto_backtrack
this.rb_simple_prompt_backtrack=create rb_simple_prompt_backtrack
this.cbx_report_duration=create cbx_report_duration
this.cb_cancel=create cb_cancel
this.cb_save=create cb_save
this.cbx_sleeps=create cbx_sleeps
this.gb_1=create gb_1
this.Control[]={this.cbx_show_attempts,&
this.cbx_use_c,&
this.cbx_show_small_digits,&
this.rb_only_backtrack,&
this.rb_simple_auto_backtrack,&
this.rb_simple_prompt_backtrack,&
this.cbx_report_duration,&
this.cb_cancel,&
this.cb_save,&
this.cbx_sleeps,&
this.gb_1}
end on

on w_options.destroy
destroy(this.cbx_show_attempts)
destroy(this.cbx_use_c)
destroy(this.cbx_show_small_digits)
destroy(this.rb_only_backtrack)
destroy(this.rb_simple_auto_backtrack)
destroy(this.rb_simple_prompt_backtrack)
destroy(this.cbx_report_duration)
destroy(this.cb_cancel)
destroy(this.cb_save)
destroy(this.cbx_sleeps)
destroy(this.gb_1)
end on

event open;cbx_sleeps.Checked = gbDoSleeps
cbx_report_duration.Checked = gbReportDuration
cbx_show_small_digits.Checked = gbShowSmallDigits
cbx_use_c.Checked = gbUseC
cbx_show_attempts.Checked = gbShowAttempts

// Set the tags on the method options (to make sure they are right)
rb_simple_prompt_backtrack.Tag = String(SIMPLE_PROMPT_BACKTRACK)
rb_simple_auto_backtrack.Tag = String(SIMPLE_AUTO_BACKTRACK)
rb_only_backtrack.Tag = String(ONLY_BACKTRACK)

CHOOSE CASE giMethod
	CASE SIMPLE_AUTO_BACKTRACK
		rb_simple_auto_backtrack.Checked = TRUE
	CASE ONLY_BACKTRACK
		rb_only_backtrack.Checked = TRUE
	CASE ELSE
		rb_simple_prompt_backtrack.Checked = TRUE
END CHOOSE

end event

event closequery;if NOT ibCloseOK then
	if MessageBox("Sudoku", "OK to close without Saving any changes you have made?", Question!, YesNo!) <> 1 then
		return 1
	end if
end if

return 0
end event

type cbx_sleeps from checkbox within w_options
integer x = 96
integer y = 56
integer width = 1106
integer height = 80
integer taborder = 10
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 67108864
string text = "&Do short pauses after solving squares"
boolean checked = true
end type

type cb_save from commandbutton within w_options
integer x = 96
integer y = 1072
integer width = 338
integer height = 112
integer taborder = 70
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
string text = "&Save"
boolean default = true
end type

event clicked;// save changes, then close

gbDoSleeps = cbx_sleeps.Checked
gbReportDuration = cbx_report_duration.Checked
gbShowSmallDigits = cbx_show_small_digits.Checked
gbUseC = cbx_use_c.Checked
gbShowAttempts = cbx_show_attempts.Checked

gnv_settings.uf_write_boolean("DoSleeps", gbDoSleeps)
gnv_settings.uf_write_boolean("ReportDuration", gbReportDuration)
gnv_settings.uf_write_boolean("ShowSmallDigits", gbShowSmallDigits)
gnv_settings.uf_write_boolean("UseC", gbUseC)
gnv_settings.uf_write_boolean("ShowAttempts", gbShowAttempts)

// Selecting and saving the processing Method is more complicated, take it from tags of radio buttons
String lsTag

if rb_simple_prompt_backtrack.Checked then
	lsTag = rb_simple_prompt_backtrack.Tag
elseif rb_simple_auto_backtrack.Checked then
	lsTag = rb_simple_auto_backtrack.Tag
elseif rb_only_backtrack.Checked then
	lsTag = rb_only_backtrack.Tag
end if

giMethod = Integer(lsTag)
if giMethod <= 0 then giMethod = SIMPLE_PROMPT_BACKTRACK
gnv_settings.uf_write_int("Method", giMethod)

ibCloseOK = TRUE
Close(Parent)

end event

type cb_cancel from commandbutton within w_options
integer x = 498
integer y = 1072
integer width = 338
integer height = 112
integer taborder = 80
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
string text = "&Cancel"
boolean cancel = true
end type

event clicked;// Close, abandoning changes

ibCloseOK = TRUE
Close(Parent)

end event

type cbx_report_duration from checkbox within w_options
integer x = 96
integer y = 176
integer width = 2057
integer height = 80
integer taborder = 20
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 67108864
string text = "&Report the time taken to solve the puzzle, if not Stepping, ignoring pauses"
end type

type gb_1 from groupbox within w_options
integer x = 96
integer y = 404
integer width = 2254
integer height = 400
integer taborder = 40
integer textsize = -10
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 67108864
string text = "Solving Method to Use"
end type

type rb_simple_prompt_backtrack from radiobutton within w_options
string tag = "1"
integer x = 142
integer y = 496
integer width = 2112
integer height = 80
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 67108864
string text = "S&imple solving rules, plus prompt to use potentially slow approach if needed"
end type

type rb_simple_auto_backtrack from radiobutton within w_options
string tag = "2"
integer x = 142
integer y = 588
integer width = 2075
integer height = 80
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 67108864
string text = "Si&mple solving rules, automatically use potentially slow approach if needed"
end type

type rb_only_backtrack from radiobutton within w_options
string tag = "3"
integer x = 142
integer y = 684
integer width = 2071
integer height = 80
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 67108864
string text = "&Only use potentially slow approach"
end type

type cbx_show_small_digits from checkbox within w_options
integer x = 96
integer y = 280
integer width = 2057
integer height = 80
integer taborder = 30
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 67108864
string text = "S&how small helper digits in each square after starting"
end type

type cbx_use_c from checkbox within w_options
integer x = 96
integer y = 840
integer width = 2162
integer height = 80
integer taborder = 50
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 67108864
string text = "In &potentially slow approach, use faster C code rather than PowerBuilder code"
end type

type cbx_show_attempts from checkbox within w_options
integer x = 96
integer y = 948
integer width = 2162
integer height = 80
integer taborder = 60
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
long backcolor = 67108864
string text = "In potentially slow &approach with PowerBuilder code, show digits being tried"
end type


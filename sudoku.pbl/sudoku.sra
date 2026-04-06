//objectcomments Generated Application Object
forward
global type sudoku from application
end type
global transaction sqlca
global dynamicdescriptionarea sqlda
global dynamicstagingarea sqlsa
global error error
global message message
end forward

global variables
constant boolean VERBOSE = TRUE
constant boolean SILENT = FALSE

// values for abIsOriginal arg to a couple of u_square functions
constant boolean ORIGINAL = TRUE
constant boolean SOLVED = FALSE

// values for abIsPossible arg to a u_square function
constant boolean POSSIBLE = TRUE
constant boolean IMPOSSIBLE = FALSE

end variables

global type sudoku from application
string appname = "sudoku"

string themepath = "C:\Program Files (x86)\Appeon\PowerBuilder 25.0\IDE\theme"
string themename = "Do Not Use Themes"
boolean nativepdfvalid = false
boolean nativepdfincludecustomfont = false
string nativepdfappname = ""
long richtextedittype = 5
long richtexteditx64type = 5
long richtexteditversion = 3
string richtexteditkey = ""
string appicon = ""
string appruntimeversion = "25.0.0.3711"
boolean manualsession = false
boolean unsupportedapierror = false
boolean ultrafast = false
boolean bignoreservercertificate = false
uint ignoreservercertificate = 0
long webview2distribution = 0
boolean webview2checkx86 = false
boolean webview2checkx64 = false
string webview2url = "https://developer.microsoft.com/en-us/microsoft-edge/webview2/"
end type
global sudoku sudoku

on sudoku.create
appname="sudoku"
message=create message
sqlca=create transaction
sqlda=create dynamicdescriptionarea
sqlsa=create dynamicstagingarea
error=create error
end on

on sudoku.destroy
destroy(sqlca)
destroy(sqlda)
destroy(sqlsa)
destroy(error)
destroy(message)
end on

event open;// calc sizing. 
// Note that 1280 x 720 pixels is the smallest monitor we are likely to run on.
// For converting points (font sizing) to pixels, assuming 96 dpi, points = pixels * .75 or pixels = points * 1.3333

// Units in these vbls are PBUnits, the sizing of things in windows
int blockSizeUnits, lineSizeUnits, borderSizeUnits, windowWidthUnits, windowHeightUnits, fontSizePoints, fontSizePixels, fontSizeUnits
int boxWidthUnits = 201
int boxHeightUnits = 220

// size for the small area within one suduku block to hold one of the possible numbers 1-9
//fontSizePoints = 7
//fontSizePixels = fontSizePoints * 1.3333
//fontSizeUnits = PixelsToUnits(fontSizePixels, XPixelsToUnits!)

//blockSizeUnits = (fontSizeUnits + 2) * 3 + 2 // assuming 2 unit borders on each size
borderSizeUnits = 6 // line thickness of border
lineSizeUnits = 4 // line thickness of lines
//MessageBox("Sudoku", "1000 width units are " + String(UnitsToPixels(1000, XUnitsToPixels!)) + " pixels")
//MessageBox("Sudoku", "1000 height units are " + String(UnitsToPixels(1000, YUnitsToPixels!)) + " pixels")

//windowWidthUnits = 4 * borderSizeUnits + 6 * lineSizeUnits + 9 * boxWidthUnits
//windowHeightUnits = 4 * borderSizeUnits + 6 * lineSizeUnits + 9 * boxHeightUnits
//MessageBox("Sudoku", "Window size: " + String(windowWidthUnits) + " x " + String(windowHeightUnits))

windowWidthUnits = 2450
windowHeightUnits = 1770
boxWidthUnits = (windowWidthUnits - (4 * borderSizeUnits + 6 * lineSizeUnits)) / 9
boxHeightUnits = (windowHeightUnits - (4 * borderSizeUnits + 6 * lineSizeUnits)) / 9
//MessageBox("Sudoku", "Box size: " + String(boxWidthUnits) + " x " + String(boxHeightUnits))

Open(w_sudoku)
end event


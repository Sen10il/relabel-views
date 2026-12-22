' ==========================================================================
'  RelabelViews v2.2.0
'
'  Goes through every sheet in order (sheet 1, 2, 3 ...). On each sheet,
'  detail, section and auxiliary views are ordered top to bottom, and left
'  to right within a row. They are then labelled A, B, C ... Z, AA, AB ...
'  in that order, carrying on across sheets.
'
'  "Same row": views whose top edges are within ROW_TOLERANCE_MM of each
'  other count as one row, ordered left to right.
'
'  Shows the planned changes first and asks before changing anything.
'  Nothing is saved.
'
'  Changes from v1:
'   - Auxiliary views are relabelled too, if their arrow has a letter.
'   - Letters on projected view arrows are left alone, and are never given to
'     another view.
'   - Long lists are split over several message boxes, so none are cut off.
'   - Uses no SOLIDWORKS type libraries, so it is not tied to one version.
'     If Tools > References shows a SOLIDWORKS library as MISSING, untick it.
'     Leave the "Extensibility" library ticked.
'   - Stops if a sheet is not loaded, instead of missing its views.
'   - If any label cannot be set, puts all the old labels back.
'   - Typed notes are still not updated, but any that mention a changed
'     letter are listed at the end so they can be fixed by hand.
'   - Warns if the drawing is read-only.
' ==========================================================================
Option Explicit

' ====== SETTINGS ===========================================================
Const ROW_TOLERANCE_MM As Double = 30   ' tops within this = same row
Const SKIP_LETTERS As String = ""       ' e.g. "IOQ" to never use I, O or Q
' ===========================================================================

Const TITLE As String = "Relabel views v2.2"
Const PAGE_CHARS As Long = 700          ' MsgBox cuts text at about 1024
Const NO_LABEL As String = "?"          ' label could not be read

' SOLIDWORKS constants, written out so no type library is needed
Const DOC_DRAWING As Long = 3           ' swDocDRAWING
Const VIEW_SECTION As Long = 2          ' swDrawingSectionView
Const VIEW_DETAIL As Long = 3           ' swDrawingDetailView
Const VIEW_AUXILIARY As Long = 5        ' swDrawingAuxiliaryView

Sub main()
    Dim swApp As Object
    Set swApp = Application.SldWorks
    RelabelDrawing swApp.ActiveDoc
End Sub

Private Sub RelabelDrawing(ByVal doc As Object)
    If doc Is Nothing Then
        ShowBox "Open a drawing first.", vbExclamation
        Exit Sub
    End If
    If doc.GetType <> DOC_DRAWING Then
        ShowBox "The active document is not a drawing.", vbExclamation
        Exit Sub
    End If

    Dim sheetNames As Variant, s As Long
    sheetNames = doc.GetSheetNames

    ' ---- Every sheet must be loaded, or its views could be missed ----
    Dim problems As New Collection
    For s = LBound(sheetNames) To UBound(sheetNames)
        If Not SheetIsLoaded(doc.Sheet(CStr(sheetNames(s)))) Then problems.Add CStr(sheetNames(s))
    Next s
    If problems.Count > 0 Then
        ShowPages "Nothing was changed. Load these sheets, then run this again:", problems, "", vbExclamation
        Exit Sub
    End If

    ' ---- Collect views in pack order ----
    Dim ordered As New Collection, sheetOf As New Collection
    Dim lines As New Collection         ' text for the preview
    Dim reserved As String              ' letters on projected view arrows: "|A|C|"
    Dim views As Variant, vw As Object, ol As Variant
    Dim cnt As Long, i As Long, lbl As String
    Dim vList() As Object, tops() As Double, lefts() As Double
    reserved = "|"

    For s = LBound(sheetNames) To UBound(sheetNames)
        views = doc.Sheet(CStr(sheetNames(s))).GetViews
        If Not IsEmpty(views) Then
            cnt = 0
            ReDim vList(0 To UBound(views) - LBound(views))
            ReDim tops(0 To UBound(views) - LBound(views))
            ReDim lefts(0 To UBound(views) - LBound(views))

            For i = LBound(views) To UBound(views)
                Set vw = views(i)
                If IsLabelledView(vw) Then
                    ol = vw.GetOutline          ' xmin, ymin, xmax, ymax (m)
                    Set vList(cnt) = vw
                    lefts(cnt) = ol(0)
                    tops(cnt) = ol(3)
                    cnt = cnt + 1
                Else
                    lbl = ArrowLabel(vw)
                    If lbl <> "" Then
                        reserved = reserved & UCase(lbl) & "|"
                        lines.Add ShortName(sheetNames(s)) & ":  " & KindName(vw) & " " & lbl & "  (kept)"
                    ElseIf vw.Type = VIEW_AUXILIARY Then
                        lines.Add ShortName(sheetNames(s)) & ":  Auxiliary, no letter found  (check it)"
                    End If
                End If
            Next i

            If cnt > 0 Then
                SortSheet vList, tops, lefts, cnt
                For i = 0 To cnt - 1
                    ordered.Add vList(i)
                    sheetOf.Add ShortName(sheetNames(s))
                Next i
            End If
        End If
    Next s

    If ordered.Count = 0 Then
        ShowBox "No lettered detail, section or auxiliary views found.", vbInformation
        Exit Sub
    End If

    ' ---- Work out the plan ----
    Dim n As Long, changes As Long, idx As Long
    Dim oldLbls() As String, newLbls() As String, tmpLbls() As String
    ReDim oldLbls(1 To ordered.Count)
    ReDim newLbls(1 To ordered.Count)
    ReDim tmpLbls(1 To ordered.Count)
    idx = 0
    For n = 1 To ordered.Count
        Do While InStr(1, reserved, "|" & LabelFor(idx) & "|") > 0
            idx = idx + 1
        Loop
        newLbls(n) = LabelFor(idx)
        idx = idx + 1
        tmpLbls(n) = "TMP" & n
        oldLbls(n) = GetLabel(ordered(n))
        If oldLbls(n) = NO_LABEL Then problems.Add sheetOf(n) & ":  " & KindName(ordered(n))
        If oldLbls(n) <> newLbls(n) Then
            changes = changes + 1
            lines.Add sheetOf(n) & ":  " & KindName(ordered(n)) & " " & oldLbls(n) & "  ->  " & newLbls(n)
        Else
            lines.Add sheetOf(n) & ":  " & KindName(ordered(n)) & " " & oldLbls(n) & "  (no change)"
        End If
    Next n

    If problems.Count > 0 Then
        ShowPages "Nothing was changed. The labels on these views could not be read:", problems, "", vbExclamation
        Exit Sub
    End If

    If changes = 0 Then
        ShowPages "All " & ordered.Count & " lettered views are already in order.", lines, "", vbInformation
        Exit Sub
    End If

    ' ---- Show the plan and ask ----
    Dim warning As String
    If IsReadOnly(doc) Then warning = "This drawing is READ-ONLY, so you may not be able to save it." & vbCrLf & vbCrLf
    If Not ShowPages(changes & " of " & ordered.Count & " view labels will change:", lines, _
                     warning & "Typed notes such as ""SEE DETAIL B"" will NOT be updated." & vbCrLf & vbCrLf & _
                     "Go ahead?", vbQuestion) Then Exit Sub

    ' ---- Remember the notes that mention a letter about to change ----
    Dim known As String, changed As String
    Dim noteList As New Collection, noteText As New Collection, noteSheet As New Collection
    known = "|"
    changed = "|"
    For n = 1 To ordered.Count
        known = known & UCase(oldLbls(n)) & "|"
        If oldLbls(n) <> newLbls(n) Then changed = changed & UCase(oldLbls(n)) & "|"
    Next n
    FindNotes doc, known, changed, noteList, noteText, noteSheet

    ' ---- Temporary labels first, so no two views clash part-way ----
    Dim ok As Boolean
    ok = ApplyLabels(ordered, tmpLbls, sheetOf, problems)
    If ok Then ok = ApplyLabels(ordered, newLbls, sheetOf, problems)

    If Not ok Then
        ' ---- Put everything back, again by way of the temporary labels ----
        Dim notRestored As New Collection, ignored As New Collection
        ApplyLabels ordered, tmpLbls, sheetOf, ignored
        ApplyLabels ordered, oldLbls, sheetOf, notRestored
    End If

    doc.ForceRebuild3 False
    doc.GraphicsRedraw2

    If ok Then
        Dim stale As New Collection, doneText As String
        ListStaleNotes noteList, noteText, noteSheet, stale
        doneText = "Done. " & ordered.Count & " views labelled " & newLbls(1) & " to " & newLbls(ordered.Count) & "."
        If stale.Count > 0 Then
            ShowPages doneText & " These notes still use an old letter, so fix them by hand:", stale, _
                      "Also check tables, blocks and dimension text, then save the drawing.", vbExclamation
        Else
            ShowBox doneText & vbCrLf & vbCrLf & "No typed notes using the old letters were found. " & _
                    "Check tables, blocks and dimension text, then save the drawing.", vbInformation
        End If
    ElseIf notRestored.Count = 0 Then
        ShowPages "Some labels could not be set, so all the old labels were put back:", problems, "", vbExclamation
    Else
        ShowPages "Relabelling failed and these labels could not be put back. " & _
                  "Close the drawing WITHOUT saving:", notRestored, "", vbCritical
    End If
End Sub

' Sets every label. Adds a line to failed for each one that did not take.
Private Function ApplyLabels(ByVal ordered As Collection, lbls() As String, _
                             ByVal sheetOf As Collection, ByVal failed As Collection) As Boolean
    Dim n As Long
    ApplyLabels = True
    For n = 1 To ordered.Count
        If Not SetLabel(ordered(n), lbls(n)) Then
            ApplyLabels = False
            failed.Add sheetOf(n) & ":  " & KindName(ordered(n)) & " " & GetLabel(ordered(n)) & _
                       "  (should be " & lbls(n) & ")"
        End If
    Next n
End Function

' Shows a list over as many message boxes as it needs.
' With vbQuestion, returns True only if the user saw every page and said Yes.
Private Function ShowPages(ByVal intro As String, ByVal lines As Collection, _
                           ByVal closing As String, ByVal icon As Long) As Boolean
    Dim pages As New Collection, page As String, n As Long, p As Long
    For n = 1 To lines.Count
        If page <> "" And Len(page) + Len(lines(n)) > PAGE_CHARS Then
            pages.Add page
            page = ""
        End If
        page = page & lines(n) & vbCrLf
    Next n
    pages.Add page

    Dim txt As String, buttons As Long, answer As Long
    For p = 1 To pages.Count
        txt = intro & vbCrLf & vbCrLf & pages(p)
        If pages.Count > 1 Then txt = txt & vbCrLf & "Page " & p & " of " & pages.Count
        If p < pages.Count Then
            txt = txt & ". OK for the next page."
            buttons = vbOKCancel
        Else
            If closing <> "" Then txt = txt & vbCrLf & closing
            buttons = vbOKOnly
            If icon = vbQuestion Then buttons = vbYesNo + vbDefaultButton2
        End If
        answer = ShowBox(txt, buttons + icon)
        If answer = vbCancel Then Exit Function
    Next p
    ShowPages = (answer = vbYes)
End Function

Private Function ShowBox(ByVal txt As String, ByVal style As Long) As Long
    ShowBox = MsgBox(txt, style, TITLE)
End Function

' Sheet names can be very long; keep each line of a list short
Private Function ShortName(ByVal nm As String) As String
    ShortName = nm
    If Len(nm) > 40 Then ShortName = Left(nm, 37) & "..."
End Function

Private Function SheetIsLoaded(ByVal sht As Object) As Boolean
    On Error Resume Next
    SheetIsLoaded = False
    SheetIsLoaded = sht.IsLoaded
End Function

Private Function IsReadOnly(ByVal doc As Object) As Boolean
    On Error Resume Next
    IsReadOnly = False
    IsReadOnly = doc.IsOpenedReadOnly
End Function

' Collects every note, on every sheet, that mentions a letter about to change.
' This includes SOLIDWORKS' own view labels; ListStaleNotes drops those later.
Private Sub FindNotes(ByVal doc As Object, ByVal known As String, ByVal changed As String, _
                      ByVal noteList As Collection, ByVal noteText As Collection, ByVal noteSheet As Collection)
    On Error Resume Next
    Dim sheetViews As Variant, vws As Variant, notes As Variant
    Dim s As Long, v As Long, k As Long, txt As String, nm As String
    sheetViews = doc.GetViews               ' per sheet: the sheet itself, then its views
    If Not IsArray(sheetViews) Then Exit Sub
    For s = LBound(sheetViews) To UBound(sheetViews)
        vws = sheetViews(s)
        If IsArray(vws) Then
            nm = ""
            nm = vws(LBound(vws)).GetName2
            For v = LBound(vws) To UBound(vws)
                notes = Empty
                notes = vws(v).GetNotes
                If IsArray(notes) Then
                    For k = LBound(notes) To UBound(notes)
                        txt = ""
                        txt = notes(k).GetText
                        If MentionsLabel(txt, known, changed) Then
                            noteList.Add notes(k)
                            noteText.Add txt
                            noteSheet.Add nm
                        End If
                    Next k
                End If
            Next v
        End If
    Next s
End Sub

' SOLIDWORKS updates its own view labels, so only typed notes are unchanged now.
' A note that can no longer be read is listed too, to be safe.
Private Sub ListStaleNotes(ByVal noteList As Collection, ByVal noteText As Collection, _
                           ByVal noteSheet As Collection, ByVal stale As Collection)
    On Error Resume Next
    Dim n As Long, txt As String
    For n = 1 To noteList.Count
        txt = noteText(n)
        txt = noteList(n).GetText
        If txt = noteText(n) Then
            txt = Replace(Replace(txt, vbCr, " "), vbLf, " ")
            If Len(txt) > 80 Then txt = Left(txt, 77) & "..."
            stale.Add ShortName(noteSheet(n)) & ":  """ & txt & """"
        End If
    Next n
End Sub

' True if the text has DETAIL, SECTION or VIEW followed by a changed letter,
' including lists such as "DETAILS B, C AND D". known and changed: "|A|C|"
Private Function MentionsLabel(ByVal txt As String, ByVal known As String, ByVal changed As String) As Boolean
    Dim i As Long, ch As String, clean As String, words As Variant, w As String, following As Boolean
    MentionsLabel = False
    txt = UCase(txt)
    For i = 1 To Len(txt)
        ch = Mid(txt, i, 1)
        If (ch >= "A" And ch <= "Z") Or (ch >= "0" And ch <= "9") Then
            clean = clean & ch
        Else
            clean = clean & " "
        End If
    Next i
    words = Split(clean, " ")
    following = False
    For i = LBound(words) To UBound(words)
        w = words(i)
        If w <> "" Then
            If InStr(1, "|DETAIL|DETAILS|DET|SECTION|SECTIONS|SECT|SEC|VIEW|VIEWS|", "|" & w & "|") > 0 Then
                following = True
            ElseIf following Then
                If InStr(1, changed, "|" & w & "|") > 0 Then
                    MentionsLabel = True
                    Exit Function
                End If
                If InStr(1, known, "|" & w & "|") = 0 And w <> "AND" And w <> "OR" Then following = False
            End If
        End If
    Next i
End Function

' Detail views and section views (incl. aligned sections) have letter labels.
' Auxiliary views count only if their arrow has a letter.
Private Function IsLabelledView(ByVal vw As Object) As Boolean
    Select Case vw.Type
        Case VIEW_DETAIL, VIEW_SECTION: IsLabelledView = True
        Case VIEW_AUXILIARY: IsLabelledView = (ArrowLabel(vw) <> "")
        Case Else: IsLabelledView = False
    End Select
End Function

' The object that holds a view's letter
Private Function LabelOwner(ByVal vw As Object) As Object
    On Error Resume Next
    Set LabelOwner = Nothing
    Select Case vw.Type
        Case VIEW_DETAIL: Set LabelOwner = vw.GetDetail
        Case VIEW_SECTION: Set LabelOwner = vw.GetSection
        Case VIEW_AUXILIARY: Set LabelOwner = vw.GetProjectionArrow
    End Select
End Function

Private Function KindName(ByVal vw As Object) As String
    Select Case vw.Type
        Case VIEW_DETAIL: KindName = "Detail"
        Case VIEW_SECTION: KindName = "Section"
        Case VIEW_AUXILIARY: KindName = "Auxiliary"
        Case Else: KindName = "View arrow"
    End Select
End Function

' Letter on the arrow of an auxiliary or projected view, or "" if none
Private Function ArrowLabel(ByVal vw As Object) As String
    On Error Resume Next
    Dim arrow As Object
    Set arrow = vw.GetProjectionArrow
    If Not arrow Is Nothing Then ArrowLabel = Trim(arrow.GetLabel)
End Function

Private Function GetLabel(ByVal vw As Object) As String
    On Error Resume Next
    Dim owner As Object
    GetLabel = NO_LABEL
    Set owner = LabelOwner(vw)
    If Not owner Is Nothing Then GetLabel = Trim(owner.GetLabel)
End Function

Private Function SetLabel(ByVal vw As Object, ByVal lbl As String) As Boolean
    On Error Resume Next
    Dim owner As Object
    SetLabel = False
    Set owner = LabelOwner(vw)
    If owner Is Nothing Then Exit Function
    If vw.Type = VIEW_SECTION Then
        Err.Clear
        owner.SetLabel2 lbl
        If Err.Number <> 0 Then
            Err.Clear
            owner.SetLabel lbl
        End If
    Else
        owner.SetLabel lbl
    End If
    SetLabel = (GetLabel(vw) = lbl)
End Function

' 0 -> A, 25 -> Z, 26 -> AA, 27 -> AB ... (skipping SKIP_LETTERS)
Private Function LabelFor(ByVal idx As Long) As String
    Dim letters As String, c As Long, k As Long
    For c = Asc("A") To Asc("Z")
        If InStr(1, SKIP_LETTERS, Chr(c), vbTextCompare) = 0 Then letters = letters & Chr(c)
    Next c
    k = Len(letters)
    Dim result As String
    idx = idx + 1
    Do While idx > 0
        result = Mid(letters, ((idx - 1) Mod k) + 1, 1) & result
        idx = (idx - 1) \ k
    Loop
    LabelFor = result
End Function

' Orders one sheet's views: rows from the top, left to right in each row
Private Sub SortSheet(vList() As Object, tops() As Double, lefts() As Double, ByVal cnt As Long)
    Dim i As Long, j As Long, tol As Double
    tol = ROW_TOLERANCE_MM / 1000#

    ' 1. Sort by top edge, highest first
    For i = 0 To cnt - 2
        For j = 0 To cnt - 2 - i
            If tops(j + 1) > tops(j) Then SwapItems vList, tops, lefts, j, j + 1
        Next j
    Next i

    ' 2. Group into rows, then sort each row left to right
    Dim rowStart As Long, rowEnd As Long
    rowStart = 0
    Do While rowStart < cnt
        rowEnd = rowStart
        Do While rowEnd + 1 < cnt
            If tops(rowStart) - tops(rowEnd + 1) <= tol Then
                rowEnd = rowEnd + 1
            Else
                Exit Do
            End If
        Loop
        For i = rowStart To rowEnd - 1
            For j = rowStart To rowEnd - 1 - (i - rowStart)
                If lefts(j + 1) < lefts(j) Then SwapItems vList, tops, lefts, j, j + 1
            Next j
        Next i
        rowStart = rowEnd + 1
    Loop
End Sub

Private Sub SwapItems(vList() As Object, tops() As Double, lefts() As Double, ByVal a As Long, ByVal b As Long)
    Dim tv As Object, td As Double
    Set tv = vList(a): Set vList(a) = vList(b): Set vList(b) = tv
    td = tops(a): tops(a) = tops(b): tops(b) = td
    td = lefts(a): lefts(a) = lefts(b): lefts(b) = td
End Sub

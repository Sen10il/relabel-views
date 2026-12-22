' ==========================================================================
'  Relabel detail and section views in order through the drawing pack
'
'  Goes through every sheet in order (sheet 1, 2, 3 ...). On each sheet,
'  detail and section views are ordered top to bottom, and left to right
'  within a row. They are then labelled A, B, C ... Z, AA, AB ... in that
'  order, carrying on across sheets.
'
'  "Same row": views whose top edges are within ROW_TOLERANCE_MM of each
'  other count as one row, ordered left to right.
'
'  Shows the planned changes first and asks before changing anything.
'  Nothing is saved.
' ==========================================================================
Option Explicit

' ====== SETTINGS ===========================================================
Const ROW_TOLERANCE_MM As Double = 30   ' tops within this = same row
Const SKIP_LETTERS As String = ""       ' e.g. "IOQ" to never use I, O or Q
' ===========================================================================

Dim swApp As SldWorks.SldWorks

Sub main()
    Set swApp = Application.SldWorks

    Dim doc As SldWorks.ModelDoc2
    Set doc = swApp.ActiveDoc
    If doc Is Nothing Then
        MsgBox "Open a drawing first.", vbExclamation
        Exit Sub
    End If
    If doc.GetType <> swDocumentTypes_e.swDocDRAWING Then
        MsgBox "The active document is not a drawing.", vbExclamation
        Exit Sub
    End If

    Dim drw As SldWorks.DrawingDoc
    Set drw = doc

    ' ---- Collect views in pack order ----
    Dim ordered As New Collection, sheetOf As New Collection
    Dim sheetNames As Variant, s As Long
    sheetNames = drw.GetSheetNames

    For s = LBound(sheetNames) To UBound(sheetNames)
        Dim views As Variant
        views = drw.Sheet(sheetNames(s)).GetViews
        If Not IsEmpty(views) Then
            Dim cnt As Long, i As Long
            Dim vList() As Object, tops() As Double, lefts() As Double
            cnt = 0
            ReDim vList(0 To UBound(views) - LBound(views))
            ReDim tops(0 To UBound(views) - LBound(views))
            ReDim lefts(0 To UBound(views) - LBound(views))

            For i = LBound(views) To UBound(views)
                Dim vw As SldWorks.View
                Set vw = views(i)
                If IsLabelledView(vw) Then
                    Dim ol As Variant
                    ol = vw.GetOutline          ' xmin, ymin, xmax, ymax (m)
                    Set vList(cnt) = vw
                    lefts(cnt) = ol(0)
                    tops(cnt) = ol(3)
                    cnt = cnt + 1
                End If
            Next i

            If cnt > 0 Then
                SortSheet vList, tops, lefts, cnt
                For i = 0 To cnt - 1
                    ordered.Add vList(i)
                    sheetOf.Add CStr(sheetNames(s))
                Next i
            End If
        End If
    Next s

    If ordered.Count = 0 Then
        MsgBox "No detail or section views found.", vbInformation, "Relabel views"
        Exit Sub
    End If

    ' ---- Show the plan ----
    Dim plan As String, n As Long, changes As Long, newLbl As String, oldLbl As String
    For n = 1 To ordered.Count
        Set vw = ordered(n)
        oldLbl = GetLabel(vw)
        newLbl = LabelFor(n - 1)
        If oldLbl <> newLbl Then changes = changes + 1
        plan = plan & sheetOf(n) & ":  " & KindName(vw) & " " & oldLbl & _
               IIf(oldLbl <> newLbl, "  ->  " & newLbl, "  (no change)") & vbCrLf
    Next n

    If changes = 0 Then
        MsgBox "All " & ordered.Count & " views are already in order." & vbCrLf & vbCrLf & plan, _
               vbInformation, "Relabel views"
        Exit Sub
    End If

    If MsgBox(changes & " of " & ordered.Count & " labels will change:" & vbCrLf & vbCrLf & plan & _
              vbCrLf & "Go ahead?", vbYesNo + vbQuestion, "Relabel views") <> vbYes Then Exit Sub

    ' ---- Pass 1: temporary labels, so no two views clash part-way ----
    For n = 1 To ordered.Count
        SetLabel ordered(n), "TMP" & n
    Next n

    ' ---- Pass 2: final labels ----
    Dim failed As String
    For n = 1 To ordered.Count
        newLbl = LabelFor(n - 1)
        If Not SetLabel(ordered(n), newLbl) Then
            failed = failed & sheetOf(n) & ": " & KindName(ordered(n)) & " (should be " & newLbl & ")" & vbCrLf
        End If
    Next n

    doc.ForceRebuild3 False
    doc.GraphicsRedraw2

    If failed = "" Then
        MsgBox "Done. " & ordered.Count & " views labelled A to " & LabelFor(ordered.Count - 1) & "." & _
               vbCrLf & "Check the drawing, then save it.", vbInformation, "Relabel views"
    Else
        MsgBox "Finished, but these could not be relabelled:" & vbCrLf & vbCrLf & failed, _
               vbExclamation, "Relabel views"
    End If
End Sub

' Detail views and section views (incl. aligned sections) have letter labels
Private Function IsLabelledView(ByVal vw As SldWorks.View) As Boolean
    Dim t As Long
    t = vw.Type
    IsLabelledView = (t = swDrawingViewTypes_e.swDrawingDetailView Or _
                      t = swDrawingViewTypes_e.swDrawingSectionView)
End Function

Private Function KindName(ByVal vw As SldWorks.View) As String
    If vw.Type = swDrawingViewTypes_e.swDrawingDetailView Then
        KindName = "Detail"
    Else
        KindName = "Section"
    End If
End Function

Private Function GetLabel(ByVal vw As SldWorks.View) As String
    On Error Resume Next
    GetLabel = "?"
    If vw.Type = swDrawingViewTypes_e.swDrawingDetailView Then
        Dim dc As Object
        Set dc = vw.GetDetail
        If Not dc Is Nothing Then GetLabel = dc.GetLabel
    Else
        Dim sec As Object
        Set sec = vw.GetSection
        If Not sec Is Nothing Then GetLabel = sec.GetLabel
    End If
End Function

Private Function SetLabel(ByVal vw As SldWorks.View, ByVal lbl As String) As Boolean
    On Error Resume Next
    SetLabel = False
    If vw.Type = swDrawingViewTypes_e.swDrawingDetailView Then
        Dim dc As Object
        Set dc = vw.GetDetail
        If dc Is Nothing Then Exit Function
        dc.SetLabel lbl
    Else
        Dim sec As Object
        Set sec = vw.GetSection
        If sec Is Nothing Then Exit Function
        Err.Clear
        sec.SetLabel2 lbl
        If Err.Number <> 0 Then
            Err.Clear
            sec.SetLabel lbl
        End If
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

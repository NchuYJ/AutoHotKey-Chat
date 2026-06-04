  #Requires AutoHotkey v2.0

  CHATGPT_AHK := "ahk_exe ChatGPT.exe"
  ACTIVATE_WAIT := 2000
  PASTE_WAIT := 250

  ClickChatInput() {
      hwnd := WinExist(CHATGPT_AHK)
      if !hwnd
          return false
      child := DllCall("FindWindowEx", "Ptr", hwnd, "Ptr", 0,
          "Str", "Chrome_RenderWidgetHostHWND", "Ptr", 0, "Ptr")
      if !child
          return false
      WinGetPos &cx, &cy, &cw, &ch, "ahk_id " child
      ControlClick "x" (cw // 2) " y" (ch - 80), child
      Sleep 300
      return true
  }

  ; Returns true if text was successfully copied, false otherwise
  CopySelectedText(&outText) {
      A_Clipboard := ""  ; clear first
      ; Re-activate the window under the mouse, in case the hotkey stole focus
      MouseGetPos ,, &hwndUnderMouse
      if hwndUnderMouse
          WinActivate "ahk_id " hwndUnderMouse
      Sleep 100
      ; SendEvent is more compatible with pdf.js / web-based controls than SendInput
      SendEvent "^c"
      if ClipWait(2) {
          outText := A_Clipboard
          return true
      }
      ; Retry with a longer press — some PDF viewers need it
      SendEvent "{Ctrl down}"
      Sleep 50
      SendEvent "c"
      Sleep 50
      SendEvent "{Ctrl up}"
      if ClipWait(1.5) {
          outText := A_Clipboard
          return true
      }
      return false
  }

  SendToChatGPT(*) {
      oldClip := A_Clipboard
      text := ""
      if !CopySelectedText(&text) {
          MsgBox "请先选中文字。`n`n提示：在 Zotero PDF 中选中文字后，请确保选中区域仍高亮后再试。"
          return
      }
      prompt := "
      (
  请把下面内容整理成 Obsidian 笔记。

  格式要求：
  # 标题

  ## 一句话总结

  ## 核心解释

  ## 重要术语

  ## 例子

  ## 我需要记住的点

  内容：
      )" "`n`n" text
      A_Clipboard := prompt
      Sleep 100
      if !WinExist(CHATGPT_AHK) {
          MsgBox "没有找到 ChatGPT 窗口。"
          A_Clipboard := oldClip
          return
      }
      WinActivate CHATGPT_AHK
      if !WinWaitActive(CHATGPT_AHK,, 3) {
          MsgBox "无法激活 ChatGPT。"
          A_Clipboard := oldClip
          return
      }
      Sleep ACTIVATE_WAIT
      if !ClickChatInput() {
          WinGetPos &x, &y, &w, &h, CHATGPT_AHK
          Click x + w // 2, y + h - 80
          Sleep 300
      }
      Send "^v"
      Sleep PASTE_WAIT
      Send "{Enter}"
      A_Clipboard := oldClip
  }

  SendRawToChatGPT(*) {
      oldClip := A_Clipboard
      text := ""
      if !CopySelectedText(&text) {
          MsgBox "请先选中文字。`n`n提示：在 Zotero PDF 中选中文字后，请确保选中区域仍高亮后再试。"
          return
      }
      A_Clipboard := text
      Sleep 100
      if !WinExist(CHATGPT_AHK) {
          MsgBox "没有找到 ChatGPT 窗口。"
          A_Clipboard := oldClip
          return
      }
      WinActivate CHATGPT_AHK
      if !WinWaitActive(CHATGPT_AHK,, 3) {
          MsgBox "无法激活 ChatGPT。"
          A_Clipboard := oldClip
          return
      }
      Sleep ACTIVATE_WAIT
      if !ClickChatInput() {
          WinGetPos &x, &y, &w, &h, CHATGPT_AHK
          Click x + w // 2, y + h - 80
          Sleep 300
      }
      Send "^v"
      Sleep PASTE_WAIT
      Send "{Enter}"
      A_Clipboard := oldClip
  }

  #n::SendRawToChatGPT()
  +#n::SendToChatGPT()
# Records docs/img/social.png, the picture that a link to this repository shows. Every command is run for real.
Output social.gif
Set Shell bash
Set FontSize 21
Set FontFamily "DejaVu Sans Mono"
Set LineHeight 1.6
Set Width 1280
Set Height 640
Set Padding 24
Set CursorBlink false
Set Theme { "name": "plain", "black": "#1e1e1e", "red": "#e5534b", "green": "#57ab5a", "yellow": "#c69026", "blue": "#539bf5", "magenta": "#b083f0", "cyan": "#39c5cf", "white": "#d4d4d4", "brightBlack": "#767676", "brightRed": "#ff938a", "brightGreen": "#6bc46d", "brightYellow": "#daaa3f", "brightBlue": "#6cb6ff", "brightMagenta": "#dcbdfb", "brightCyan": "#56d4dd", "brightWhite": "#ffffff", "background": "#1e1e1e", "foreground": "#d4d4d4", "selection": "#444444", "cursor": "#d4d4d4" }
Set TypingSpeed 5ms
Hide
Type "exec su - sam"
Enter
Sleep 700ms
Type "curl -fsSL https://raw.githubusercontent.com/mansoor-mamnoon/clamp/main/install.sh | sh; cd Downloads"
Enter
Wait+Line@30s /Downloads\$$/
Type "clear"
Enter
Sleep 400ms
Show
Type "# a zip from someone i don't know. is it safe?"
Enter
Type "clamp check holiday-photos.zip"
Enter
Sleep 800ms
Type "# take the photos, leave the rest"
Enter
Type "clamp x holiday-photos.zip"
Enter
Sleep 800ms
Type "ls holiday-photos/"
Enter
Sleep 800ms
Screenshot social.png
Sleep 200ms

on run {daemon_file, agent_file, user}

  set prefs_dir to "/Users/" & user & "/Library/Preferences/com.filidesk.FiliDesk/"
  set prefs_toml to quoted form of (prefs_dir & "FiliDesk.toml")
  set prefs2_toml to quoted form of (prefs_dir & "FiliDesk2.toml")

  set sh1 to "echo " & quoted form of daemon_file & " > /Library/LaunchDaemons/com.filidesk.FiliDesk_service.plist && chown root:wheel /Library/LaunchDaemons/com.filidesk.FiliDesk_service.plist;"

  set sh2 to "echo " & quoted form of agent_file & " > /Library/LaunchAgents/com.filidesk.FiliDesk_server.plist && chown root:wheel /Library/LaunchAgents/com.filidesk.FiliDesk_server.plist;"

  set sh3 to "cp -rf " & prefs_toml & " /var/root/Library/Preferences/com.filidesk.FiliDesk/;"

  set sh4 to "cp -rf " & prefs2_toml & " /var/root/Library/Preferences/com.filidesk.FiliDesk/;"

  set sh5 to "launchctl bootout system/com.filidesk.FiliDesk_service 2>/dev/null || launchctl unload -w /Library/LaunchDaemons/com.filidesk.FiliDesk_service.plist 2>/dev/null || true; launchctl bootstrap system /Library/LaunchDaemons/com.filidesk.FiliDesk_service.plist 2>/dev/null || launchctl load -w /Library/LaunchDaemons/com.filidesk.FiliDesk_service.plist;"

  set sh to sh1 & sh2 & sh3 & sh4 & sh5

  do shell script sh with prompt "FiliDesk wants to install daemon and agent" with administrator privileges
end run

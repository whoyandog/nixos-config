{userName, ...}: {
  users.users.${userName} = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "video"
      "input"
      "i2c"
      "ydotool"
    ];
  };
}


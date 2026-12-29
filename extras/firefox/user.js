// Loaded at every Firefox start.
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);    // reads chrome/*.css
user_pref("browser.uidensity", 1);                                          // compact top bar
// Kept on so Firefox still draws the logo; userContent.css hides the box itself.
user_pref("browser.newtabpage.activity-stream.showSearch", true);
// Do not show a saved old copy of the home page at startup.
user_pref("browser.startup.homepage.abouthome_cache.enabled", false);
// Do not complete addresses while typing; suggestions still show below.
user_pref("browser.urlbar.autoFill", false);
// Slower, softer scrolling. Lower numbers are slower; the defaults are 40 and 100.
user_pref("apz.gtk.pangesture.pixel_delta_mode_multiplier", 44);    // touchpad; doubled because Hyprland already halves it (hyprland.lua)
user_pref("mousewheel.default.delta_multiplier_y", 60);             // mouse wheel
user_pref("general.smoothScroll.msdPhysics.enabled", true);         // spring-like easing

if not (hl.plugin and hl.plugin.hyprcapture) then
	return
end

hl.config({
	plugin = {
		hyprcapture = {
			-- Selection & overlay
			default_mode = "region",
			fusion_mode = true,
			selection_guides = true,
			fullscreen_scope = "all",
			overlay_scope = "fix",
			remember_settings = true,

			-- Window appearance
			window_background = "follow-system",
			window_border = "keep",
			window_shadow = "keep",

			-- Notifications (mako via notify-send) & thumbnail
			notification_backend = "system",
			screenshot_notification = true,
			show_thumbnail = true,
			thumbnail_timeout_ms = 5000,
			thumbnail_monitor = "active",

			-- Screenshot output
			save = true,
			clipboard = true,
			save_dir = "$XDG_PICTURES_DIR/Screenshots",
			filename_template = "Screenshot-%Y-%m-%d-%H%M%S.png",
			include_cursor = false,

			-- OCR in annotation editor (press O or click Live text)
			ocr_mode = "text_layer",
			ocr_engine = "tesseract",
			ocr_languages = "eng",

			-- Recording output
			record_save_dir = "$XDG_VIDEOS_DIR/Screenrecords",
			record_filename_template = "Recording-%Y-%m-%d-%H%M%S.mp4",
			record_format = "mp4",
			record_fps = 30,
			record_codec = "auto",
			record_window_backend = "auto",
			record_audio = "off",
			record_audio_mix = "voice-priority",
			record_audio_echo_cancellation = 0,
		},
	},
})

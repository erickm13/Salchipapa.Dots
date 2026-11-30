local M = {}

local KEYS = {
	"File size", "Duration", "Overall bit rate",
	"Width", "Height", "Frame rate",
	"Channel(s)", "Sampling rate",
}

function M:peek(job)
	local cache = ya.file_cache(job)
	if not cache then return end

	local img_h = math.floor(job.area.h * 0.55)
	local txt_h = job.area.h - img_h

	local img_area = ui.Rect {
		x = job.area.x, y = job.area.y,
		w = job.area.w, h = img_h,
	}
	local txt_area = ui.Rect {
		x = job.area.x, y = job.area.y + img_h,
		w = job.area.w, h = txt_h,
	}

	-- Extract thumbnail if not cached
	if not fs.cha(cache) then
		local child = Command("ffmpeg")
			:arg({ "-i", tostring(job.file.url), "-vframes", "1", "-ss", "00:00:03", tostring(cache), "-y" })
			:stderr(Command.NULL)
			:spawn()
		if child then child:wait() end
	end

	if fs.cha(cache) then
		ya.image_show(cache, img_area)
	end

	-- Get mediainfo
	local child = Command("mediainfo")
		:arg({ tostring(job.file.url) })
		:stdout(Command.PIPED)
		:stderr(Command.NULL)
		:spawn()

	if not child then return end
	local output = child:wait_with_output()
	if not output or output.stdout == "" then return end

	local lines = {}
	local seen = {}
	for line in output.stdout:gmatch("[^\n]+") do
		for _, key in ipairs(KEYS) do
			if line:find("^" .. key .. "%s*:") and not seen[key] then
				seen[key] = true
				lines[#lines + 1] = ui.Line(line)
				break
			end
		end
	end

	ya.preview_widget(job, ui.Text(lines):area(txt_area))
end

function M:seek() end

return M

local function run_in_terminal(cmd)
	-- Open a split terminal and run the command
	vim.cmd("rightbelow vsplit")
	vim.cmd("terminal " .. cmd)
	vim.cmd("startinsert")
end

function CompileAndRun(runtime_args)
	runtime_args = runtime_args or ""
	vim.cmd("write")

	-- 1. Check for Makefile
	if vim.fn.filereadable("Makefile") == 1 then
		run_in_terminal("make && echo '--- Press Enter to close ---' && read")
		return
	end

	-- 2. CMake
	if vim.fn.filereadable("CMakeLists.txt") == 1 then
		local build_dir = "build"

		if vim.fn.isdirectory(build_dir) == 0 then
			vim.fn.mkdir(build_dir)
		end

		if vim.fn.filereadable(build_dir .. "/Makefile") == 0 then
			run_in_terminal(
				"cd "
					.. build_dir
					.. " && cmake -DCMAKE_BUILD_TYPE=Debug -DCMAKE_EXPORT_COMPILE_COMMANDS=1 .. && ln -sf compile_commands.json .. && make && echo '--- Press Enter to close ---' && read"
			)
		else
			run_in_terminal("cd " .. build_dir .. " && make && echo '--- Press Enter to close ---' && read")
		end
		return
	end

	-- 3. Single file fallback
	local filename = vim.fn.expand("%")
	local execname = vim.fn.expand("%:r")
	local filetype = vim.bo.filetype

	local cmd = ""

	if filetype == "c" then
		cmd = string.format(
			"gcc -Wall -g %s -o %s && ./%s %s; echo '--- Press Enter to close ---'; read",
			filename,
			execname,
			execname,
			runtime_args
		)
	elseif filetype == "cpp" then
		cmd = string.format(
			"g++ -Wall -g -std=c++17 %s -o %s && ./%s %s; echo '--- Press Enter to close ---'; read",
			filename,
			execname,
			execname,
			runtime_args
		)
	elseif filetype == "zig" then
		cmd = string.format(
			"zig build-exe %s && ./%s %s; echo '--- Press Enter to close ---'; read",
			filename,
			execname,
			runtime_args
		)
	elseif filetype == "rust" then
		cmd = string.format(
			"rustc %s -o %s && ./%s %s; echo '--- Press Enter to close ---'; read",
			filename,
			execname,
			execname,
			runtime_args
		)
	else
		print("No compile configuration for filetype: " .. filetype)
		return
	end

	run_in_terminal(cmd)
end

_G.CompileAndRun = CompileAndRun

--!strict
--[[
	luxyX - Core/Signal.luau
	Lightweight, leak-free Signal & Maid cleanup utilities.
]]

export type Connection = {
	Connected: boolean,
	Disconnect: (self: Connection) -> (),
}

export type Signal<T...> = {
	Connect: (self: Signal<T...>, fn: (T...) -> ()) -> Connection,
	Once: (self: Signal<T...>, fn: (T...) -> ()) -> Connection,
	Fire: (self: Signal<T...>, T...) -> (),
	Wait: (self: Signal<T...>) -> T...,
	Destroy: (self: Signal<T...>) -> (),
}

export type Maid = {
	GiveTask: <T>(self: Maid, taskItem: T) -> T,
	DoCleaning: (self: Maid) -> (),
	Destroy: (self: Maid) -> (),
}

local SignalModule = {}

local SignalClass = {}
SignalClass.__index = SignalClass

function SignalModule.new(): any
	return setmetatable({
		_listeners = {},
		_destroyed = false,
	}, SignalClass)
end

function SignalClass:Connect(fn: (...any) -> ()): Connection
	assert(type(fn) == "function", "[luxyX.Signal] Listener must be a function")
	if self._destroyed then
		return {
			Connected = false,
			Disconnect = function() end,
		}
	end

	local entry = {
		fn = fn,
		connected = true,
	}
	table.insert(self._listeners, entry)

	local connection: Connection = {
		Connected = true,
		Disconnect = function(conn)
			if not conn.Connected then
				return
			end
			conn.Connected = false
			entry.connected = false
			local idx = table.find(self._listeners, entry)
			if idx then
				table.remove(self._listeners, idx)
			end
		end,
	}

	return connection
end

function SignalClass:Once(fn: (...any) -> ()): Connection
	local conn: Connection
	conn = self:Connect(function(...: any)
		conn:Disconnect()
		fn(...)
	end)
	return conn
end

function SignalClass:Fire(...: any)
	if self._destroyed then
		return
	end
	local snapshot = table.clone(self._listeners)
	for _, entry in ipairs(snapshot) do
		if entry.connected then
			task.spawn(entry.fn, ...)
		end
	end
end

function SignalClass:Wait(): ...any
	local thread = coroutine.running()
	self:Once(function(...: any)
		task.spawn(thread, ...)
	end)
	return coroutine.yield()
end

function SignalClass:Destroy()
	self._destroyed = true
	table.clear(self._listeners)
end

-- Maid: tracks RBXScriptConnections, Signals, Instances, and cleanup callbacks
local MaidClass = {}
MaidClass.__index = MaidClass

function SignalModule.newMaid(): Maid
	return setmetatable({
		_tasks = {},
	}, MaidClass) :: any
end

function MaidClass:GiveTask<T>(taskItem: T): T
	if taskItem ~= nil then
		table.insert(self._tasks, taskItem)
	end
	return taskItem
end

function MaidClass:DoCleaning()
	local tasks = self._tasks
	for i = #tasks, 1, -1 do
		local item = tasks[i]
		tasks[i] = nil
		local itemType = typeof(item)
		if itemType == "RBXScriptConnection" then
			if (item :: RBXScriptConnection).Connected then
				(item :: RBXScriptConnection):Disconnect()
			end
		elseif itemType == "Instance" then
			(item :: Instance):Destroy()
		elseif itemType == "function" then
			pcall(item)
		elseif itemType == "table" then
			if type(item.Disconnect) == "function" then
				pcall(item.Disconnect, item)
			elseif type(item.Destroy) == "function" then
				pcall(item.Destroy, item)
			elseif type(item.DoCleaning) == "function" then
				pcall(item.DoCleaning, item)
			end
		end
	end
end

function MaidClass:Destroy()
	self:DoCleaning()
end

return SignalModule

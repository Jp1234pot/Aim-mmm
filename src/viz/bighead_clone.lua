--!strict

export type CloneAdapter = {
	allowedClass: (className: string) -> boolean,
	hasAttachment: (template: any, attachmentName: string) -> boolean,
	clonePart: (part: any) -> any?,
	getChildren: (part: any) -> { any },
	destroyPart: (part: any) -> (),
	setName: (part: any, name: string) -> (),
}

local BigHeadClone = {}

function BigHeadClone.copyOf(template: any, adapter: CloneAdapter): any?
	if template == nil then
		return nil
	end

	local copy = adapter.clonePart(template)
	if copy == nil then
		return nil
	end

	for _, child in ipairs(adapter.getChildren(copy)) do
		local className = (child :: any).ClassName
		if type(className) == "string" and adapter.allowedClass(className) then
			continue
		end
		adapter.destroyPart(child)
	end

	adapter.setName(copy, "BigHead")
	return copy
end

function BigHeadClone.filterAttachments(candidates: { any }, template: any, adapter: CloneAdapter): { any }
	local matched: { any } = {}
	for _, item in ipairs(candidates) do
		local attachment = (item :: any).attachment
		if attachment ~= nil and adapter.hasAttachment(template, tostring(attachment)) then
			table.insert(matched, item)
		end
	end
	return matched
end

return table.freeze(BigHeadClone)

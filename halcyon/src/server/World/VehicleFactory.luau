--!strict
-- Builds drivable vehicles from Config/Vehicles entries using physics constraints:
--   * Cars: chassis + VehicleSeat; 4 motor-driven wheels (HingeConstraint, Motor); front
--     wheels sit on steering knuckles turned by a Servo hinge. VehicleSeat supplies
--     Throttle/Steer input on keyboard, touch thumbstick and gamepad alike.
--   * Boats: buoyant hull + LinearVelocity/AngularVelocity driven by the same seat input.
-- The driver's client simulates its own car (network ownership), see client VehicleController.
local Kit = require(script.Parent.Kit)

local VehicleFactory = {}

local function weld(a: BasePart, b: BasePart)
	local w = Instance.new("WeldConstraint")
	w.Part0 = a
	w.Part1 = b
	w.Parent = a
end

local function attachment(parent: BasePart, cf: CFrame, name: string): Attachment
	local a = Instance.new("Attachment")
	a.Name = name
	a.CFrame = cf
	a.Parent = parent
	return a
end

local function plate(parent: BasePart, text: string, cf: CFrame, face: Enum.NormalId)
	local p = Kit.part({
		Name = "Plate",
		Size = Vector3.new(2.4, 0.8, 0.1),
		CFrame = cf,
		Color = Color3.fromRGB(245, 245, 235),
		Anchored = false,
		CanCollide = false,
		Massless = true,
		Parent = parent.Parent,
	})
	weld(parent, p)
	local label = Kit.sign(
		p,
		text,
		{
			face = face,
			color = Color3.fromRGB(20, 30, 80),
			font = Enum.Font.Arcade,
			ppu = 40,
			lightInfluence = 1,
			brightness = 1,
		}
	)
	label.Name = "PlateText"
end

local function seat(model: Model, chassis: BasePart, offset: Vector3, isDriver: boolean): BasePart
	local s = Instance.new(if isDriver then "VehicleSeat" else "Seat") :: any
	s.Name = if isDriver then "DriveSeat" else "Seat"
	s.Size = Vector3.new(2, 1, 2)
	s.Transparency = 1
	s.CanCollide = false
	s.Massless = true
	s.CFrame = chassis.CFrame * CFrame.new(offset)
	s.Anchored = false
	if isDriver then
		s.MaxSpeed = 0
		s.Torque = 0
		s.HeadsUpDisplay = false
	end
	s.Parent = model
	weld(chassis, s)
	return s
end

function VehicleFactory.build(
	def,
	opts: {
		color: Color3?,
		material: Enum.Material?,
		plate: string?,
		cframe: CFrame,
		ownerId: number,
		wheelDirection: number,
	}
): Model
	local model = Instance.new("Model")
	model.Name = def.name
	model:SetAttribute("VehicleId", def.id)
	model:SetAttribute("OwnerId", opts.ownerId)
	model:SetAttribute("TopSpeed", def.topSpeed)
	model:SetAttribute("Torque", def.torque)
	model:SetAttribute("Steer", def.steer)
	model:SetAttribute("Class", def.class)
	model:SetAttribute("WheelDirection", opts.wheelDirection)
	model:SetAttribute("Engine", def.engine)
	model:SetAttribute("Horn", def.horn)
	if def.trail then
		model:SetAttribute("Trail", def.trail)
	end
	model:AddTag("PlayerVehicle")

	local size = Vector3.new(def.size[1], def.size[2], def.size[3])
	local color = opts.color or Color3.fromRGB(def.color[1], def.color[2], def.color[3])
	local isBoat = def.class == "boat"
	local isBike = def.class == "bike"

	local chassis = Kit.part({
		Name = "Chassis",
		Size = Vector3.new(size.X, size.Y * 0.45, size.Z),
		CFrame = opts.cframe,
		Color = color,
		Material = opts.material or Enum.Material.SmoothPlastic,
		Anchored = false,
		CustomPhysicalProperties = PhysicalProperties.new(if isBoat then 0.35 else 0.9, 0.3, 0.1),
		Parent = model,
	})
	model.PrimaryPart = chassis
	local h = chassis.Size.Y

	-- Cabin / body shape
	if not isBike then
		local cabin = Kit.part({
			Name = "Cabin",
			Size = Vector3.new(
				size.X * 0.86,
				size.Y * 0.45,
				size.Z * (if def.class == "utility" then 0.4 else 0.5)
			),
			CFrame = chassis.CFrame * CFrame.new(
				0,
				h / 2 + size.Y * 0.22,
				size.Z * (if def.class == "utility" then -0.05 else 0.05)
			),
			Color = Color3.fromRGB(30, 36, 48),
			Material = Enum.Material.Glass,
			Transparency = 0.25,
			Anchored = false,
			Massless = true,
			CanCollide = false,
			Parent = model,
		})
		weld(chassis, cabin)
	end
	-- Lights: headlights (front = -Z) and tail lights
	for _, side in { -1, 1 } do
		local head = Kit.part({
			Name = "Headlight",
			Size = Vector3.new(1.2, 0.6, 0.2),
			CFrame = chassis.CFrame * CFrame.new(side * (size.X / 2 - 1), 0, -size.Z / 2 - 0.05),
			Color = Color3.fromRGB(255, 250, 230),
			Material = Enum.Material.Neon,
			Anchored = false,
			Massless = true,
			CanCollide = false,
			Parent = model,
		})
		weld(chassis, head)
		local tail = Kit.part({
			Name = "Taillight",
			Size = Vector3.new(1.2, 0.5, 0.2),
			CFrame = chassis.CFrame * CFrame.new(side * (size.X / 2 - 1), 0, size.Z / 2 + 0.05),
			Color = Color3.fromRGB(200, 20, 30),
			Material = Enum.Material.Neon,
			Anchored = false,
			Massless = true,
			CanCollide = false,
			Parent = model,
		})
		weld(chassis, tail)
		if side == 1 then
			local beam = Kit.light(head, Color3.fromRGB(255, 245, 220), 50, 0, "SpotLight") :: SpotLight
			beam.Name = "Beam"
			beam.Face = Enum.NormalId.Front
			beam.Angle = 70
		end
	end
	-- Underglow / trail anchor for signature cars
	if def.trail then
		local glow = Kit.part({
			Name = "Underglow",
			Size = Vector3.new(size.X - 1, 0.2, size.Z - 2),
			CFrame = chassis.CFrame * CFrame.new(0, -h / 2 - 0.1, 0),
			Color = color,
			Material = Enum.Material.Neon,
			Transparency = 0.3,
			Anchored = false,
			Massless = true,
			CanCollide = false,
			Parent = model,
		})
		weld(chassis, glow)
		local a0 = attachment(chassis, CFrame.new(-size.X / 2 + 0.5, -h / 2, size.Z / 2), "TrailA")
		local a1 = attachment(chassis, CFrame.new(size.X / 2 - 0.5, -h / 2, size.Z / 2), "TrailB")
		local trail = Instance.new("Trail")
		trail.Attachment0 = a0
		trail.Attachment1 = a1
		trail.Lifetime = 0.6
		trail.Color = ColorSequence.new(color, Color3.new(1, 1, 1))
		trail.Transparency = NumberSequence.new(0.2, 1)
		trail.LightEmission = 1
		trail.Parent = chassis
	end
	if opts.plate and opts.plate ~= "" and not isBoat then
		plate(
			chassis,
			opts.plate,
			chassis.CFrame * CFrame.new(0, -h / 4, size.Z / 2 + 0.06),
			Enum.NormalId.Back
		)
	end

	-- Seats
	seat(model, chassis, Vector3.new(if isBike then 0 else -size.X / 4, h / 2 + 0.5, 0), true)
	local passengers = def.seats - 1
	for i = 1, passengers do
		local row = math.floor((i + 1) / 2)
		local col = if i % 2 == 1 then 1 else -1
		if isBoat then
			seat(model, chassis, Vector3.new(col * size.X / 4, h / 2 + 0.5, -row * 4 + size.Z / 4), false)
		else
			seat(
				model,
				chassis,
				Vector3.new(
					if row == 0 then size.X / 4 else col * size.X / 4,
					h / 2 + 0.5,
					if i == 1 then 0 else 3.5
				),
				false
			)
		end
	end

	if isBoat then
		-- Drive frame = chassis frame (X right, Y up, Z back). The client sets
		-- PlaneVelocity = (-throttle * topSpeed, 0): forward along -Z, no sideways drift.
		local drive = attachment(chassis, CFrame.new(), "Drive")
		local lv = Instance.new("LinearVelocity")
		lv.Name = "Thrust"
		lv.Attachment0 = drive
		lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
		lv.PrimaryTangentAxis = Vector3.zAxis
		lv.SecondaryTangentAxis = Vector3.xAxis
		lv.RelativeTo = Enum.ActuatorRelativeTo.Attachment0
		lv.PlaneVelocity = Vector2.zero
		lv.MaxForce = def.torque * 40
		lv.Parent = chassis
		local av = Instance.new("AngularVelocity")
		av.Name = "Yaw"
		av.Attachment0 = drive
		av.RelativeTo = Enum.ActuatorRelativeTo.World
		av.AngularVelocity = Vector3.zero
		av.MaxTorque = def.torque * 60
		av.Parent = chassis
		-- Upright frame: primary axis points up so PrimaryAxisParallel keeps the hull level.
		local up = attachment(chassis, CFrame.fromMatrix(Vector3.zero, Vector3.yAxis, -Vector3.xAxis), "Up")
		local upright = Instance.new("AlignOrientation")
		upright.Name = "Upright"
		upright.Mode = Enum.OrientationAlignmentMode.OneAttachment
		upright.Attachment0 = up
		upright.AlignType = Enum.AlignType.PrimaryAxisParallel
		upright.PrimaryAxis = Vector3.yAxis
		upright.MaxTorque = def.torque * 200
		upright.Responsiveness = 20
		upright.Parent = chassis
		return model
	end

	-- Wheels
	local radius = if isBike then 1.4 else math.max(1.4, size.Y * 0.42)
	local width = if isBike then 0.8 else 1.4
	local wheelY = -h / 2 + radius * 0.35
	local axleZ = size.Z / 2 - radius - 0.6
	local positions = if isBike
		then { { 0, axleZ, false }, { 0, -axleZ, true } }
		else {
			{ size.X / 2 - width / 2 + 0.2, axleZ, false },
			{ -size.X / 2 + width / 2 - 0.2, axleZ, false },
			{ size.X / 2 - width / 2 + 0.2, -axleZ, true },
			{ -size.X / 2 + width / 2 - 0.2, -axleZ, true },
		}
	local steerFrame = CFrame.fromMatrix(Vector3.zero, Vector3.yAxis, -Vector3.xAxis)
	for i, wp in positions do
		local x, z, front = wp[1], wp[2], wp[3]
		local localPos = Vector3.new(x, wheelY, z)
		local wheel = Kit.part({
			Name = "Wheel" .. i,
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(width, radius * 2, radius * 2),
			CFrame = chassis.CFrame * CFrame.new(localPos),
			Color = Color3.fromRGB(25, 25, 28),
			Material = Enum.Material.Rubber,
			Anchored = false,
			CustomPhysicalProperties = PhysicalProperties.new(1, def.grip, 0, 100, 1),
			Parent = model,
		})
		wheel:AddTag("VehicleWheel")
		local hub = Kit.part({
			Name = "Rim",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(width + 0.1, radius * 1.1, radius * 1.1),
			CFrame = wheel.CFrame,
			Color = Color3.fromRGB(190, 190, 200),
			Material = Enum.Material.Metal,
			Anchored = false,
			Massless = true,
			CanCollide = false,
			Parent = model,
		})
		weld(wheel, hub)
		local mount: BasePart = chassis
		if front then
			local knuckle = Kit.part({
				Name = "Knuckle" .. i,
				Size = Vector3.new(0.6, 0.6, 0.6),
				CFrame = chassis.CFrame * CFrame.new(localPos),
				Transparency = 1,
				CanCollide = false,
				Anchored = false,
				Parent = model,
			})
			local a0 = attachment(chassis, CFrame.new(localPos) * steerFrame, "Steer" .. i)
			local a1 = attachment(knuckle, steerFrame, "Steer")
			local servo = Instance.new("HingeConstraint")
			servo.Name = "Steering"
			servo.Attachment0 = a0
			servo.Attachment1 = a1
			servo.ActuatorType = Enum.ActuatorType.Servo
			servo.AngularSpeed = 5
			servo.ServoMaxTorque = 1e6
			servo.LimitsEnabled = true
			servo.LowerAngle = -def.steer
			servo.UpperAngle = def.steer
			servo.Parent = chassis
			mount = knuckle
		end
		local m0 = attachment(mount, if front then CFrame.new() else CFrame.new(localPos), "Axle" .. i)
		local m1 = attachment(wheel, CFrame.new(), "Axle")
		local motor = Instance.new("HingeConstraint")
		motor.Name = "Motor"
		motor.Attachment0 = m0
		motor.Attachment1 = m1
		motor.ActuatorType = Enum.ActuatorType.Motor
		motor.MotorMaxTorque = def.torque
		motor.MotorMaxAcceleration = math.huge
		motor.AngularVelocity = 0
		motor:SetAttribute("Radius", radius)
		motor.Parent = mount
	end
	-- Bikes stay upright
	if isBike then
		local att =
			attachment(chassis, CFrame.fromMatrix(Vector3.zero, Vector3.yAxis, -Vector3.xAxis), "Upright")
		local align = Instance.new("AlignOrientation")
		align.Mode = Enum.OrientationAlignmentMode.OneAttachment
		align.Attachment0 = att
		align.AlignType = Enum.AlignType.PrimaryAxisParallel
		align.PrimaryAxis = Vector3.yAxis
		align.MaxTorque = 4e5
		align.Responsiveness = 25
		align.Parent = chassis
	end
	return model
end

return VehicleFactory

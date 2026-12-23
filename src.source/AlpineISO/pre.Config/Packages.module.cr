def packages : Array(String)
  values = alpine.packages.dup
  if guest_agent?
    values.concat(["qemu-guest-agent", "qemu-guest-agent-openrc"])
  end
  values.uniq
end

def guest_agent? : Bool
  alpine.packages.includes?("qemu-guest-agent") ||
    alpine.services.values.any? do |names|
      names.includes?("qemu-guest-agent")
    end
end

def consolefont? : Bool
  alpine.services.values.any? do |names|
    names.includes?("consolefont")
  end
end

def modules : Array(String)
  values = alpine.modules.dup
  values << "virtio_console" if guest_agent?
  values.uniq
end

from max.gpu.host import DeviceContext
from std.sys import has_accelerator

def run() raises:
    with DeviceContext() as ctx:
        print("Found GPU:", ctx.name())

def main() raises:
    comptime if has_accelerator():
        run()
    else:
        print("No compatible GPU found")

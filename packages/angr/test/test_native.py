"""Runtime check for the nanobind native modules of the angr suite.

pyvex._pyvex (VEX lifting) runs in every angr project, angr.unicornlib is the
native unicorn bridge. Both compile against the nixpkgs nanobind, so drive each
one: lift a block with pyvex, and run shellcode through unicornlib.State.
"""

import unicorn
from unicorn.x86_const import UC_X86_REG_RAX

import angr.unicornlib as unicornlib
import pyvex

# pyvex._pyvex: "mov rax, 42" lifts to a put of rax = 42
irsb = pyvex.lift(b"\x48\xc7\xc0\x2a\x00\x00\x00\x90", 0x1000, pyvex.ARCH_AMD64)
puts = [s for s in irsb.statements if s.tag == "Ist_Put"]
assert len(puts) == 1, irsb.statements
assert puts[0].data.tag == "Iex_Const", puts[0].data.tag
assert puts[0].data.con.value == 42, puts[0].data.con.value
print("lifted", len(irsb.statements), "statements, rax =", puts[0].data.con.value)

# angr.unicornlib: run a 2-iteration counter loop, then hlt
BASE = 0x1000
uc = unicorn.Uc(unicorn.UC_ARCH_X86, unicorn.UC_MODE_64)
uc.mem_map(BASE, 0x1000)
loop = bytes.fromhex(
    "48c7c000000000"  # mov rax, 0
    "48ffc0"          # inc rax
    "4883f802"        # cmp rax, 2
    "75f7"            # jne inc
    "f4"              # hlt
)
uc.mem_write(BASE, loop)

state = unicornlib.State(uc._uch.value, unicornlib.SimOSEnum.SIMOS_LINUX, False, False, False)
state.set_tracking(True, False)
state.hook()
state.start(BASE, 100)
blocks = state.step()
print("unicorn blocks:", blocks, "bbls:", [hex(a) for a in state.bbl_addrs()])
state.unhook()
assert blocks > 0, "the native unicorn run executed no block"
assert uc.reg_read(UC_X86_REG_RAX) == 2, uc.reg_read(UC_X86_REG_RAX)
print("OK")

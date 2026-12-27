// Tidepuff Dark (Agua + Dark): baiacu das aguas sem luz.
import base from "./tidepuff.mjs"
import { sombrio } from "./sombrio.mjs"
export default sombrio(base, { rampas: { azul: "06041a 0e0a2c 181040 261858 3a2478 5c3ca8 a078f0", creme: "1e1238 342050 503470 745094 9c74b8 d0a8e4", boca: "6c1040 b03070 f080b0" }, brasas: { front: [[30, 50], [150, 60], [176, 100]], attack: [[40, 60], [160, 40]] } })

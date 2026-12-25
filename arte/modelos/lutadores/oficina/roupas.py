"""Pedidos de pintura do corpo, um por lutador. uso: python3 -I roupas.py id pasta_das_fotos > pedidos.json   (grava em pasta/pintura)"""
import sys,json
CIMA={
"maldita":"shaggy wine red fake fur coat with painted tufts, worn black tank top with folds and holes, bandages with weave, spiked leather collar, painted locks in the bleached blond hair",
"invocadora":"thick brown hide coat with hand sewn stitches and worn creases, grey fur trim with painted tufts, feathers, ribbed red wool sweater, white braided hair with painted locks, carved bone spears with rope",
"dj":"glossy pink and navy puffer jacket with soft shine and folds between the tubes, white printed shirt with folds, gold chain, scratched headphones, small vinyl player on the wrist",
"ronin":"faded indigo kimono with deep cloth folds and worn hems, red cloth sash with frayed ends, bandages with weave, old lacquered armour plates with chips and red cords, wrinkled muscled forearms with thin scars",
"campea":"wine red wrestling suit with cloth folds, stitched seams and cracked golden paint on the lightning, engraved golden champion belt, strong arms with soft muscle shading and small scars, tape on the wrist with weave",
"entregadora":"nylon delivery jacket in black, white and orange with crisp folds, zips and scuffs, lime straps with stitches, plastic parts with scratches, curly black hair with painted locks",
"medica":"dirty off-white lab coat with folds, stitched pockets and old stains, ribbed purple sweater, worn leather belts with buckles, glossy green rubber gloves with wrinkles, glass bags with liquid",
"sucateiro":"heavy dark leather apron with creases, scratches and grease, stained vest, strong hairy arms with soft muscle shading, orange industrial magnet with chipped paint and copper wire, worn leather straps",
"capoeirista":"green cloth vest with golden trim, folds and embroidery, dark brown skin with soft muscle shading and warm highlights, braided cord belt, bead necklaces, dreadlocks with painted strands, wooden bow with green tape",
"elementos":"coarse orange linen robe with deep folds, darned patches and worn hems, blue trim with stitches, thick rope belt, bandages with weave, strong arms and chest with soft muscle shading, wrinkles and scars, red tattoos, painted strands in the big brown beard and hair",
"motoqueira":"black leather biker jacket with creases, worn edges and stitched seams, scratched steel shoulder plate, orange springs, cream shirt with folds, painted locks in the copper hair",
"vocalista":"black leather coat with creases, worn edges and stitched seams, bone spikes with cracks, studded bracelets, pale lilac skin with soft muscle shading, tattoo, painted locks in the long black hair with one white lock",
"apostador":"heavy black hooded cape and long coat with deep cloth folds, stitched seams and worn edges, purple satin lapels and vest with folds, brown leather belts with creases, scratched golden ornaments, white mask with fine chips and thin cracks",
"maldita_fera":"dark cracked stone-like skin with glowing red cracks and soft muscle shading, shaggy red fur with painted tufts, old bone skull with cracks, torn denim with frayed threads",
}
BAIXO={
"maldita":"torn dark jeans with frayed holes, seams and washed folds, shaggy wine red fur hem, one brown and one black worn boot with laces and creases",
"invocadora":"long brown hide coat with stitches and creases, grey fur hem with painted tufts, dark trousers, worn leather boots with straps",
"dj":"teal track trousers with deep soft folds, side stripes with stitches, chunky sneakers with scuffs, laces and seams",
"ronin":"faded brown hakama with long pleats, patches and worn hems, red sash with frayed ends, straw sandals with weave",
"campea":"wine red wrestling suit with folds and cracked golden paint, strong thighs with muscle shading, padded knee pads with stitched stars, tall laced boots with creases",
"entregadora":"black sport shorts with folds and seams, scratched knee pads, wrinkled socks, roller skates with lime laces, scuffs and stitched seams",
"medica":"dirty off-white lab coat with folds, stitched pockets and stains, dark trousers, worn black rubber boots with straps and buckles",
"sucateiro":"heavy dark leather apron with creases, scratches and grease, brown work trousers with patches, seams and folds, worn boots with laces",
"capoeirista":"white cotton trousers with deep folds, green patch with stitches, dusty hems, braided cord belt, bare brown feet with soft shading",
"elementos":"coarse orange linen robe with deep folds and torn hems, dark grey trousers with folds and seams, thick rope belt with knots, worn shoes with creases",
"motoqueira":"dark red leather leg covers with creases, stitched seams and steel studs, worn jeans, leather boots with scratched steel toes",
"vocalista":"long black leather coat tails with red lining and worn edges, dark red trousers with laces and folds, tall boots with buckles and creases",
"apostador":"heavy black and purple cloth with deep folds, worn hems and embroidery, leather boots with creases and scratches",
"maldita_fera":"dark cracked stone-like skin with glowing red cracks, torn denim shorts with frayed threads and seams, bare clawed feet",
}
k,p=sys.argv[1:3]
print(json.dumps([dict(sai=f"{p}/pintura/{v}_{h}.png",refs=[f"{p}/{v}_{h}.png"],texto=f"Add fine hand painted detail to this 3D render of a game character: {t[k]}, confident dark ink lines in the folds, visible brush strokes. Keep every color, every object, the face, the framing, pose and silhouette exactly as they are. Soft even light, same plain grey background.") for h,t in(("cima",CIMA),("baixo",BAIXO)) for v in"fced"]))

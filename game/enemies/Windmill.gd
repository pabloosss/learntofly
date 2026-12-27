extends RefCounted

# Ten sam budynek i skrzydło w krajobrazie oraz na trasie.
const TOWER="""
	<path d="M12 193L34 43L97 42L121 193Q73 203 12 193Z" fill="#fff1c9" stroke="#563940" stroke-width="4.6"/>
	<path d="M35 44L68 45L48 106L45 147L50 196L14 192Z" fill="#e4b580" stroke="none"/>
	<path d="M34 52L100 50L104 66L30 71ZM22 134L111 128L115 161L19 170Z" fill="#956660" opacity=".52" stroke="none"/>
	<path d="M76 11L75 4L96 8L81 12L77 10V25" fill="#d83f32" stroke="#a8392b"/>
	<path d="M21 53Q22 28 56 13L66 6L80 13Q102 21 112 50Z" fill="#c52e31" stroke="#612f3b" stroke-width="4.6"/>
	<path d="M52 47L66 9Q93 18 107 45L82 43L85 49Z" fill="#ff5729" stroke="none"/>
	<path d="M68 13Q93 20 105 44M100 58L107 107M112 149L118 189" stroke="#ffcd82" stroke-width="4"/>
	<path d="M27 40L57 38M27 53L110 50" stroke="#714042" stroke-width="4"/>
	<path d="M54 112V88Q65 76 77 88V112ZM96 107V92L100 91L103 105Z" fill="#507284" stroke="#945238" stroke-width="3"/>
	<path d="M65 85V112M53 98H78M50 113H82" stroke="#fff1cd" stroke-width="3"/>
	<path d="M37 80L43 79M83 69H90M79 118H87M86 114H92M95 171H104M26 178H35M34 174H41M28 105H32" stroke="#af7453" stroke-width="3.5"/>
	<path d="M11 118L11 137L122 132L121 113M26 137V119M43 137V118M63 136V117M84 135V116M102 134V115M7 117L124 112M22 138L29 157M110 132L106 152" stroke="#7b4b37" stroke-width="3.6"/>
	<path d="M6 132Q65 139 126 128V138Q71 147 6 141Z" fill="#996342" stroke="#52313c" stroke-width="4.6"/>
	<path d="M8 133Q69 139 125 129" stroke="#e8aa66" stroke-width="3"/>
	<path d="M48 197V165Q64 143 82 164V197Z" fill="#84452c" stroke="#5d2f3c" stroke-width="4.6"/>
	<path d="M58 163V195M72 164V195M75 186H80M15 189L43 190" stroke="#c4864c" stroke-width="3"/>
	<path d="M4 197L23 190L34 195L37 189L50 200L16 201ZM86 199L99 194L103 186L108 192L117 189L130 198Z" fill="#8ca345" stroke="none"/>
	"""
const SAIL="""
	<path d="M24 174L23 9" stroke="#653e2b" stroke-width="7"/>
	<path d="M23 139L24 5L3 6L4 44L7 71L3 108L6 131Z" fill="#fff8d8" stroke="#573145" stroke-width="3.65"/>
	<path d="M5 10L21 6L22 133L13 128L14 74Z" fill="#ffe9af" stroke="none"/>
	<path d="M4 18L22 16M5 116L22 119" stroke="#f5432a" stroke-width="10"/>
	<path d="M27 131L43 117V3L26 7Z" fill="#e7c696" stroke="#573145" stroke-width="3.65"/>
	<path d="M27 28L42 23M27 50L42 45M27 73L42 68M27 95L42 90M27 118L42 113" stroke="#93573d" stroke-width="4"/>
	<path d="M25 168L24 12" stroke="#ffc470" stroke-width="2"/>
	"""
const AXLE = Vector2(130,124)
const REST = 32.0
const HOUSING = '<g transform="translate(130 124) scale(1.66 1.33) translate(-66 -58)" stroke="#31343b" stroke-width="2">' + TOWER + '</g>'
const BLADE = '<g transform="scale(.86 .70) translate(-23 -173)" stroke="#31343b" stroke-width="2">' + SAIL + '</g>'
const HUB = '<circle r="13" fill="#75432e" stroke="#442d31" stroke-width="4"/><path d="M-9 -4L-4 -9L4 -9" stroke="#da995d" stroke-width="3"/><circle r="5" fill="#42454a" stroke="#382a2a" stroke-width="2"/>'

# Portret i podgląd w warsztacie składają się z tych samych części co animacja.
static func angle(t):
	return deg_to_rad(REST)+t*1.04

static func rotor(degrees):
	var art=""
	for i in 4:
		art+='<g transform="rotate(%s)">'%str(degrees+i*90)+BLADE+'</g>'
	return art+HUB

static func still(degrees=REST):
	return HOUSING+'<g transform="translate(130 124)">'+rotor(degrees)+'</g>'

# Czworokąty płócien korzystają z tej samej osi i fazy co wirnik na ekranie.
const SAIL_CORNERS = [Vector2(-17,-118), Vector2(17,-119), Vector2(16,-36), Vector2(-15,-29)]

static func corners(t):
	var pts = PackedVector2Array()
	var phase = angle(t)
	for i in 4:
		var a = phase + i * PI * .5
		for p in SAIL_CORNERS:
			pts.append(p.rotated(a))
	return pts

# Sprawdzamy każde płótno osobno, aby przerwa między nimi pozostała pusta.
static func edge(pts,y,side,left,right):
	var distance=-INF
	if absf(y)>122:return distance
	for base in range(0,16,4):
		var lo=INF
		var hi=-INF
		for i in 4:
			var a=pts[base+i]
			var b=pts[base+(i+1)%4]
			if (a.y>y)==(b.y>y):continue
			var x=lerpf(a.x,b.x,(y-a.y)/(b.y-a.y))
			lo=minf(lo,x)
			hi=maxf(hi,x)
		if lo<=right and hi>=left and hi>=lo:
			distance=maxf(distance,-lo if side>0 else hi)
	return distance

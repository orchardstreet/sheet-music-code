\version "2.22.0"

\header {
  title = "Vistas"
  composer = "William Lupinacci"
  tagline = ##f
}

% ==========================================
% USER KNOBS (MIDI Balance & Fade)
% ==========================================
rhodesTrebleGain    = #0.40
rhodesIntroMidGain  = #0.52
rhodesIntroEndGain  = #0.65
rhodesLeadGain      = #1.10
rhodesBoostGain     = #1.38
rhodesBellGain      = #0.14
magicDingGain       = #0.55
rhodesBassGain      = #1.30
fingerBassGain      = #1
dxGain              = #0.85
dxBellGain          = #0.25
descendDoubledScale = #0.75
fluteGain           = #0.85
violinGain          = #0.5
fermataTempo        = #60
closerPasses        = #2
fadeFloor           = #0.05
quietFadeFloor      = #0.03

global = {
  \key c \major
  \time 4/4
  \tempo 4 = 120
  \tag #'layout {
    s1*16 \bar "||"
    \mark \default % [A] Bar 17
    s1*10 \bar "||"
    \mark \default % [B] Bar 27
    s1*10
    \mark \default % [C] Bar 37 (Closer)
    s1*10
  }
  \tag #'midi {
    s1*15
    \tempo 4 = $(inexact->exact (round fermataTempo))
    s1
    \tempo 4 = 120
  }
}

% Computed MIDI velocity targets (clamped 0.0 - 1.0)
rhodesBaseVel          = #(/ 90.0 127.0)
rhodesTrebleVel        = #(min 1.0 (max 0.0 (* rhodesBaseVel rhodesTrebleGain)))
rhodesIntroMidVel      = #(min 1.0 (max 0.0 (* rhodesBaseVel rhodesIntroMidGain)))
rhodesIntroEndVel      = #(min 1.0 (max 0.0 (* rhodesBaseVel rhodesIntroEndGain)))
rhodesLeadVel          = #(min 1.0 (max 0.0 (* rhodesBaseVel rhodesLeadGain)))
rhodesBoostVel         = #(min 1.0 (max 0.0 (* rhodesBaseVel rhodesBoostGain)))
rhodesBellVel          = #(min 1.0 (max 0.0 (* rhodesBaseVel rhodesBellGain)))
rhodesDingVel          = #(min 1.0 (max 0.0 (* rhodesBaseVel magicDingGain 0.60)))
rhodesBassVel          = #(min 1.0 (max 0.0 (* rhodesBaseVel rhodesBassGain)))
fingerBassIntroVel     = #(min 1.0 (max 0.0 (* rhodesBaseVel fingerBassGain 0.35)))
fingerBassVel          = #(min 1.0 (max 0.0 (* rhodesBaseVel fingerBassGain)))
dxVel                  = #(min 1.0 (max 0.0 (* rhodesBaseVel dxGain)))
dxBellVel              = #(min 1.0 (max 0.0 (* rhodesBaseVel dxBellGain)))
dxDingVel              = #(min 1.0 (max 0.0 (* rhodesBaseVel magicDingGain)))
rhodesBoostDescendVel  = #(min 1.0 (max 0.0 (* rhodesBaseVel rhodesBoostGain descendDoubledScale)))
rhodesBellDescendVel   = #(min 1.0 (max 0.0 (* rhodesBaseVel rhodesBellGain descendDoubledScale)))
dxBellDescendVel       = #(min 1.0 (max 0.0 (* rhodesBaseVel dxBellGain descendDoubledScale)))
fluteVel               = #(min 1.0 (max 0.0 (* rhodesBaseVel fluteGain)))
violinVel              = #(min 1.0 (max 0.0 (* rhodesBaseVel violinGain)))

#(define (fade-val step)
   (+ fadeFloor (* (- 1.0 fadeFloor) (/ (- 15.0 step) 15.0))))

#(define (fade-eight-quiet-val step)
   (+ quietFadeFloor (* (- 1.0 quietFadeFloor) (/ (- 31.0 step) 31.0))))

midiFullExpr = \tag #'midi { \set Staff.midiExpression = #1.0 }

% MIDI-only CC11 decay simulation (sheet music uses clean sustained ties + Ped.)
fadeBarOverlay = {
  \tag #'midi {
    \set Staff.midiExpression = #(fade-val 0)  s16
    \set Staff.midiExpression = #(fade-val 1)  s16
    \set Staff.midiExpression = #(fade-val 2)  s16
    \set Staff.midiExpression = #(fade-val 3)  s16
    \set Staff.midiExpression = #(fade-val 4)  s16
    \set Staff.midiExpression = #(fade-val 5)  s16
    \set Staff.midiExpression = #(fade-val 6)  s16
    \set Staff.midiExpression = #(fade-val 7)  s16
    \set Staff.midiExpression = #(fade-val 8)  s16
    \set Staff.midiExpression = #(fade-val 9)  s16
    \set Staff.midiExpression = #(fade-val 10) s16
    \set Staff.midiExpression = #(fade-val 11) s16
    \set Staff.midiExpression = #(fade-val 12) s16
    \set Staff.midiExpression = #(fade-val 13) s16
    \set Staff.midiExpression = #(fade-val 14) s16
    \set Staff.midiExpression = #(fade-val 15) s16
  }
}

fadeHold = #(define-music-function (music) (ly:music?)
  #{ << \fadeBarOverlay $music >> #})

fadeEightBeatsOverlay = {
  \tag #'midi {
    \set Staff.midiExpression = #(fade-eight-quiet-val 0)  s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 1)  s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 2)  s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 3)  s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 4)  s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 5)  s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 6)  s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 7)  s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 8)  s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 9)  s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 10) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 11) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 12) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 13) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 14) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 15) s16 |
    \set Staff.midiExpression = #(fade-eight-quiet-val 16) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 17) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 18) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 19) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 20) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 21) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 22) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 23) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 24) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 25) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 26) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 27) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 28) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 29) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 30) s16
    \set Staff.midiExpression = #(fade-eight-quiet-val 31) s16
  }
}

fadeEightBeats = #(define-music-function (music) (ly:music?)
  #{
    \tag #'midi { \set Staff.midiExpression = #1.0 }
    << \fadeEightBeatsOverlay $music >>
  #})

% MIDI-only gain switches
midiTrebleGain = \tag #'midi {
  \set Staff.midiInstrument = #"electric piano 1"
  \set Voice.midiInstrument = #"electric piano 1"
  \set Staff.midiExpression = #1.0
  \set Staff.midiMinimumVolume = #rhodesTrebleVel
  \set Staff.midiMaximumVolume = #rhodesTrebleVel
  \set Voice.midiMinimumVolume = #rhodesTrebleVel
  \set Voice.midiMaximumVolume = #rhodesTrebleVel
  <>\mf
}

midiRhodesIntroMidGain = \tag #'midi {
  \set Staff.midiInstrument = #"electric piano 1"
  \set Voice.midiInstrument = #"electric piano 1"
  \set Staff.midiExpression = #1.0
  \set Staff.midiMinimumVolume = #rhodesIntroMidVel
  \set Staff.midiMaximumVolume = #rhodesIntroMidVel
  \set Voice.midiMinimumVolume = #rhodesIntroMidVel
  \set Voice.midiMaximumVolume = #rhodesIntroMidVel
  <>\mf
}

midiRhodesIntroEndGain = \tag #'midi {
  \set Staff.midiInstrument = #"electric piano 1"
  \set Voice.midiInstrument = #"electric piano 1"
  \set Staff.midiExpression = #1.0
  \set Staff.midiMinimumVolume = #rhodesIntroEndVel
  \set Staff.midiMaximumVolume = #rhodesIntroEndVel
  \set Voice.midiMinimumVolume = #rhodesIntroEndVel
  \set Voice.midiMaximumVolume = #rhodesIntroEndVel
  <>\mf
}

midiRhodesLeadGain = \tag #'midi {
  \set Staff.midiInstrument = #"electric piano 1"
  \set Voice.midiInstrument = #"electric piano 1"
  \set Staff.midiExpression = #1.0
  \set Staff.midiMinimumVolume = #rhodesLeadVel
  \set Staff.midiMaximumVolume = #rhodesLeadVel
  \set Voice.midiMinimumVolume = #rhodesLeadVel
  \set Voice.midiMaximumVolume = #rhodesLeadVel
  <>\mf
}

midiRhodesBoostGain = \tag #'midi {
  \set Staff.midiInstrument = #"electric piano 1"
  \set Voice.midiInstrument = #"electric piano 1"
  \set Staff.midiExpression = #1.0
  \set Staff.midiMinimumVolume = #rhodesBoostVel
  \set Staff.midiMaximumVolume = #rhodesBoostVel
  \set Voice.midiMinimumVolume = #rhodesBoostVel
  \set Voice.midiMaximumVolume = #rhodesBoostVel
  <>\mf
}

midiRhodesDescendGain = \tag #'midi {
  \set Staff.midiInstrument = #"electric piano 1"
  \set Voice.midiInstrument = #"electric piano 1"
  \set Staff.midiExpression = #1.0
  \set Staff.midiMinimumVolume = #rhodesBoostDescendVel
  \set Staff.midiMaximumVolume = #rhodesBoostDescendVel
  \set Voice.midiMinimumVolume = #rhodesBoostDescendVel
  \set Voice.midiMaximumVolume = #rhodesBoostDescendVel
  <>\mf
}

midiRhodesBellDescendGain = \tag #'midi {
  \set Staff.midiInstrument = #"electric piano 1"
  \set Voice.midiInstrument = #"electric piano 1"
  \set Staff.midiExpression = #1.0
  \set Staff.midiMinimumVolume = #rhodesBellDescendVel
  \set Staff.midiMaximumVolume = #rhodesBellDescendVel
  \set Voice.midiMinimumVolume = #rhodesBellDescendVel
  \set Voice.midiMaximumVolume = #rhodesBellDescendVel
  <>\mf
}

midiRhodesDingGain = \tag #'midi {
  \set Staff.midiInstrument = #"electric piano 1"
  \set Voice.midiInstrument = #"electric piano 1"
  \set Staff.midiExpression = #1.0
  \set Staff.midiMinimumVolume = #rhodesDingVel
  \set Staff.midiMaximumVolume = #rhodesDingVel
  \set Voice.midiMinimumVolume = #rhodesDingVel
  \set Voice.midiMaximumVolume = #rhodesDingVel
  <>\mf
}

midiBassGain = \tag #'midi {
  \set Staff.midiInstrument = #"electric piano 1"
  \set Voice.midiInstrument = #"electric piano 1"
  \set Staff.midiExpression = #1.0
  \set Staff.midiMinimumVolume = #rhodesBassVel
  \set Staff.midiMaximumVolume = #rhodesBassVel
  \set Voice.midiMinimumVolume = #rhodesBassVel
  \set Voice.midiMaximumVolume = #rhodesBassVel
  <>\mf
}

midiFingerBassIntroGain = \tag #'midi {
  \set Staff.midiInstrument = #"electric bass (finger)"
  \set Voice.midiInstrument = #"electric bass (finger)"
  \set Staff.midiExpression = #1.0
  \set Staff.midiMinimumVolume = #fingerBassIntroVel
  \set Staff.midiMaximumVolume = #fingerBassIntroVel
  \set Voice.midiMinimumVolume = #fingerBassIntroVel
  \set Voice.midiMaximumVolume = #fingerBassIntroVel
  <>\mf
}

midiFingerBassNormGain = \tag #'midi {
  \set Staff.midiInstrument = #"electric bass (finger)"
  \set Voice.midiInstrument = #"electric bass (finger)"
  \set Staff.midiExpression = #1.0
  \set Staff.midiMinimumVolume = #fingerBassVel
  \set Staff.midiMaximumVolume = #fingerBassVel
  \set Voice.midiMinimumVolume = #fingerBassVel
  \set Voice.midiMaximumVolume = #fingerBassVel
  <>\mf
}

midiDxBellDescendGain = \tag #'midi {
  \set Staff.midiInstrument = #"electric piano 2"
  \set Voice.midiInstrument = #"electric piano 2"
  \set Staff.midiExpression = #1.0
  \set Staff.midiMinimumVolume = #dxBellDescendVel
  \set Staff.midiMaximumVolume = #dxBellDescendVel
  \set Voice.midiMinimumVolume = #dxBellDescendVel
  \set Voice.midiMaximumVolume = #dxBellDescendVel
  <>\mf
}

midiDxDingGain = \tag #'midi {
  \set Staff.midiInstrument = #"electric piano 2"
  \set Voice.midiInstrument = #"electric piano 2"
  \set Staff.midiExpression = #1.0
  \set Staff.midiMinimumVolume = #dxDingVel
  \set Staff.midiMaximumVolume = #dxDingVel
  \set Voice.midiMinimumVolume = #dxDingVel
  \set Voice.midiMaximumVolume = #dxDingVel
  <>\mf
}

midiDxNormGain = \tag #'midi {
  \set Staff.midiInstrument = #"electric piano 2"
  \set Voice.midiInstrument = #"electric piano 2"
  \set Staff.midiExpression = #1.0
  \set Staff.midiMinimumVolume = #dxVel
  \set Staff.midiMaximumVolume = #dxVel
  \set Voice.midiMinimumVolume = #dxVel
  \set Voice.midiMaximumVolume = #dxVel
  <>\mf
}

bassTailRiffOct = #(define-music-function (low high) (ly:pitch? ly:pitch?)
  #{
    r2 r4 < $low $high >8-. < $low $high >8-. |
    r4 < $low $high >8-. < $low $high >8-. r2 |
  #})

% ==========================================
% SHARED 10-BAR BLOCKS
% ==========================================
dxHighBellMusic = {
  R1*2
  \midiDxBellDescendGain
  \fadeEightBeats {
    \tag #'layout { \ottava #1 <>\p }
    d'''8( b''8 g''8 e''8)~ e''2~ |
    e''1 \tag #'layout \ottava #0 |
  }
  R1*2
  \midiDxDingGain
  \fadeEightBeats {
    r4 \tag #'layout { \ottava #1 <>\mp } \tag #'midi <>\mf d'''4~ d'''2~ |
    d'''1 \tag #'layout \ottava #0 |
  }
  R1*2
}

rhodesHighBellMusic = {
  R1*2
  \midiRhodesBellDescendGain
  \fadeEightBeats {
    d'''8( b''8 g''8 e''8)~ e''2~ |
    e''1 |
  }
  R1*2
  \midiRhodesDingGain
  \fadeEightBeats {
    r4 \tag #'midi <>\mf d'''4~ d'''2~ |
    d'''1 |
  }
  R1*2
}

highBellHitsPedal = {
  s1*2
  s1\sustainOn |
  s2. s8. s16\sustainOff |
  s1*2
  s4 s2.\sustainOn |
  s2. s8. s16\sustainOff |
  s1*2
}

rhodesLoopMusic = {
  \fadeEightBeats {
    a'8( g'8 e''4)~ e''2~ |
    e''1 |
  }
  \fadeEightBeats {
    d''8( b'8 g'8 e'8)~ e'2~ |
    e'1 |
  }
  \fadeEightBeats {
    a8( c'8 e'8 d''8)~ d''2~ |
    d''1 |
  }
  \fadeEightBeats {
    b,8( d8 d''4)~ d''2~ |
    d''1 |
  }
  \midiFullExpr
  <d' fis' a'>1~ |
  <d' fis' a'>1 |
}

dxPassTwoLayout = {
  a'8\mp( g'8 e''4)~ e''2~ |
  e''1 |
  d''8( b'8 g'8 e'8)~ e'2~ |
  e'1 |
  a8( c'8 e'8 d''8)~ d''2~ |
  d''1 |
  \clef bass b,8( d8 \clef treble d''4)~ d''2~ |
  d''1 |
  <d' fis' a'>1~ |
  <d' fis' a'>1 |
}

% Idiomatic two-handed Rhodes layout for Pass 1 (17-26) & Closer (37-46)
rhodesPassOneUpperLayout = {
  a'8( g'8 e''4)~ e''2~ |
  e''1 |
  \ottava #1
  d'''8(_\markup \italic "lightly" b''8 g''8 e''8)~ e''2~ |
  e''1 \ottava #0 |
  a8( c'8 e'8 d''8)~ d''2~ |
  d''1 |
  r4 <d'' d'''>4~ <d'' d'''>2~ |
  <d'' d'''>1 |
  <d' fis' a'>1~ |
  <d' fis' a'>1 |
}

rhodesPassOneLowerLayout = {
  R1*2
  \clef treble
  d''8( b'8 g'8 e'8)~ e'2~ |
  e'1 \clef bass |
  R1*2
  b,8( d8\laissezVibrer) r4 r2 |
  R1 |
  R1*2
}

% Idiomatic two-handed Rhodes layout for Pass 2 (27-36, tucks to \mp under Flute/Violin)
rhodesPassTwoUpperLayout = {
  a'8( g'8 e''4)~ e''2~ |
  e''1 |
  d''8( b'8 g'8 e'8)~ e'2~ |
  e'1 |
  a8( c'8 e'8 d''8)~ d''2~ |
  d''1 |
  r4 d''4~ d''2~ |
  d''1 |
  <d' fis' a'>1~ |
  <d' fis' a'>1 |
}

rhodesPassTwoLowerLayout = {
  R1*6
  b,8( d8\laissezVibrer) r4 r2 |
  R1 |
  R1*2
}

% Centered PianoStaff dynamics for human Rhodes players (layout only)
rhodesDynamicsLayout = {
  s1\mp |
  s1*11
  s1\< |
  s1 |
  s1\mf |
  s1 |
  % [A] Bars 17-26
  s1\mf |
  s1*9
  % [B] Bars 27-36
  s1\mp |
  s1*9
  % [C] Bars 37-46 (Closer)
  \repeat volta #closerPasses {
    s1\mf |
    s1*9
  }
}

rhodesPassOneMidi = {
  \midiRhodesLeadGain
  \fadeEightBeats {
    a'8( g'8 e''4)~ e''2~ |
    e''1 |
  }
  \midiRhodesDescendGain
  \fadeEightBeats {
    d''8( b'8 g'8 e'8)~ e'2~ |
    e'1 |
  }
  \midiRhodesLeadGain
  \fadeEightBeats {
    a8( c'8 e'8 d''8)~ d''2~ |
    d''1 |
  }
  \midiRhodesBoostGain
  \fadeEightBeats {
    b,8( d8 d''4)~ d''2~ |
    d''1 |
  }
  \midiRhodesLeadGain
  <d' fis' a'>1~ |
  <d' fis' a'>1 |
}

rhodesBellChannelMusic = {
  R1*16
  \rhodesHighBellMusic
  R1*10
  \repeat volta #closerPasses {
    \rhodesHighBellMusic
  }
}

rhodesBellChannelPedal = {
  s1*16
  \highBellHitsPedal
  s1*10
  \repeat volta #closerPasses {
    \highBellHitsPedal
  }
}

loopPedal = {
  s1\sustainOn |
  s1 |
  s1\sustainOff\sustainOn |
  s1 |
  s1\sustainOff\sustainOn |
  s1 |
  s1\sustainOff\sustainOn |
  s1 |
  s1\sustainOff\sustainOn |
  s2. s8. s16\sustainOff |
}

% MIDI Bass blocks (preserve exact multi-octave stacks)
bassPassOneMusic = {
  <c, c>4 r4 <c, c>8 r8 r8 <c, c>8~ |
  <c, c>1 |
  <g,, g,>2.~ <g,, g,>8 <g,, g,>8~ |
  <g,, g,>1 |
  <a,, a,>4 r4 <a,, a,>8 r8 r8 <a,, a,>8~ |
  <a,, a,>1 |
  R1*2
  <b,, b,>2 <b,, b,>2 |
  <b,, b,>1 |
}

bassLoopMusic = {
  <a,,, a,, a,>4. <g,, g,>8 <fis,, fis,>8 <e,, e,>8 <d,, d,>8 <e,, e,>8 |
  <a,, a,>4. <e,, e,>8 <d,, d,>8 <e,, e,>8 <b,,, b,,>8 <d,, d,>8 |
  <e,, e,>4. <d, d>4. <g, g>4 |
  \tuplet 3/2 { <fis,, fis,>4 <d, d>4 <a,, a,>4 } <g,, g,>8 r8 r4 |
  <c,, c,>8 <e,, e,>8 <g,, g,>8 <c,, c, d, d>8~ <c,, c, d, d>2 |
  <a,, a,>1 |
  <b,, b,>4. <b,, b,>8 <b,, b,>8 <b,, b,>8 <b,, b,>8 r8 |
  <b,, b,>1 |
  <d, d>4. <d, d>8 <d, d>8 <d, d>8 <d, d>8 r8 |
  <d, d>1 |
}

% Sheet Music Bass blocks (playable 5-string electric bass range B0-G2)
bassPassOneLayout = {
  c4\mf r4 c8 r8 r8 c8~ |
  c1 |
  g,2.~ g,8 g,8~ |
  g,1 |
  a,4 r4 a,8 r8 r8 a,8~ |
  a,1 |
  R1*2
  b,2 b,2 |
  b,1 |
}

bassLoopLayout = {
  a,4.\mp g,8 fis,8 e,8 d,8 e,8 |
  a,4. e,8 d,8 e,8 b,,8 d,8 |
  e,4. d4. g4 |
  \tuplet 3/2 { fis,4 d4 a,4 } g,8 r8 r4 |
  c,8 e,8 g,8 <c, d>8~ <c, d>2 |
  a,1 |
  b,4. b,8 b,8[ b,8] b,8 r8 |
  b,1 |
  d4. d8 d8[ d8] d8 r8 |
  d1 |
}

% ==========================================
% 1. RHODES ELECTRIC PIANO
% ==========================================
rhodesUpperMusic = {
  \midiTrebleGain
  r2 r4 <a c' e' b'>4->~ |
  <a c' e' b'>1 |

  r2 r4 <f' a' d'' c''>4->~ |
  <f' a' d'' c''>1 |

  \midiFullExpr e'8 b'8 d''8 a''8( gis''2)~ |
  \fadeHold gis''1 |

  \midiFullExpr a'8 cis''8 f''8( e''8)~ e''2~ |
  \fadeHold e''1 |

  \midiFullExpr g'8 b'8 e''8( d''8)~ d''2~ |
  \fadeHold d''1 |

  \midiFullExpr e''8( c''8 a'8 g'8)~ g'2~ |
  \fadeHold g'1 |

  \midiRhodesIntroMidGain e'8 gis'8 b'8 e''8~ e''2~ |
  \fadeHold e''1 |

  \midiRhodesIntroEndGain f'8 g'8 a'8 d''8 g''2~ |
  \fadeHold g''1\fermata |

  % Bars 17-26
  \tag #'layout \rhodesPassOneUpperLayout
  \tag #'midi   \rhodesPassOneMidi

  % Bars 27-36
  \tag #'layout \rhodesPassTwoUpperLayout
  \tag #'midi   { \midiTrebleGain \rhodesLoopMusic }

  % Bars 37-46 (Closer)
  \repeat volta #closerPasses {
    \tag #'layout \rhodesPassOneUpperLayout
    \tag #'midi   \rhodesPassOneMidi
  }
}

rhodesLowerMusic = {
  % Bars 1-2
  \tag #'layout {
    <<
      { \voiceOne r8 c8[ e8 b8] r2 | s1 }
      \new Voice { \voiceTwo a,1~ | a,1 }
    >> \oneVoice |
  }
  \tag #'midi {
    <<
      { \voiceOne \midiBassGain s8 c8[ e8 b8] r2 | s1 }
      \new Voice \with {
        midiInstrument = #"electric piano 1"
        midiMinimumVolume = #rhodesBassVel
        midiMaximumVolume = #rhodesBassVel
      } { \voiceTwo <>\mf a,1~ | a,1 }
    >> \oneVoice |
  }

  % Bars 3-4
  \clef treble
  \tag #'layout {
    <<
      { \voiceOne r8 a'8[ d''8( c''8)] r4 s4 }
      \new Voice { \voiceTwo f'2. \oneVoice r4 }
    >> \oneVoice |
  }
  \tag #'midi {
    <<
      { \voiceOne \midiTrebleGain s8 a'8[ d''8( c''8)] r2 }
      \new Voice \with {
        midiInstrument = #"electric piano 1"
        midiMinimumVolume = #rhodesTrebleVel
        midiMaximumVolume = #rhodesTrebleVel
      } { \voiceTwo <>\mf f'2. s4 }
      \new Voice \with {
        midiInstrument = #"electric piano 1"
      } { \oneVoice s2. r4 }
    >> \oneVoice |
  }
  R1 \clef bass |

  % Bars 5-46
  \midiBassGain
  R1*11
  R1\fermata
  \tag #'layout {
    \rhodesPassOneLowerLayout
    \rhodesPassTwoLowerLayout
    \repeat volta #closerPasses { \rhodesPassOneLowerLayout }
  }
  \tag #'midi {
    R1*10
    R1*10
    \repeat volta #closerPasses { R1*10 }
  }
}

rhodesUpperPedalLine = {
  \set Staff.pedalSustainStyle = #'mixed
  s2\sustainOn <>\sustainOff s4 s4\sustainOn |
  s1 |
  s2\sustainOff\sustainOn <>\sustainOff s4 s4\sustainOn |
  s1 |
  s1\sustainOff\sustainOn |
  s1 |
  s1\sustainOff\sustainOn |
  s1 |
  s1\sustainOff\sustainOn |
  s1 |
  s1\sustainOff\sustainOn |
  s1 |
  s1\sustainOff\sustainOn |
  s1 |
  s1\sustainOff\sustainOn |
  s2. s8. s16\sustainOff |
  \loopPedal
  \loopPedal
  \repeat volta #closerPasses {
    \loopPedal
  }
}

rhodesLowerPedalLine = \rhodesUpperPedalLine

% ==========================================
% 1B. YAMAHA DX7
% ==========================================
dxMusic = {
  \clef treble
  R1*15
  R1\fermata
  \dxHighBellMusic
  \tag #'layout \dxPassTwoLayout
  \tag #'midi   { \midiDxNormGain \rhodesLoopMusic }
  \repeat volta #closerPasses {
    \dxHighBellMusic
  }
}

dxPedalLine = {
  \set Staff.pedalSustainStyle = #'mixed
  s1*16
  \highBellHitsPedal
  \loopPedal
  \repeat volta #closerPasses {
    \highBellHitsPedal
  }
}

% ==========================================
% 1C. FLUTE & VIOLIN
% ==========================================
melodySoloBars = {
  a'4. g'8 fis'8 e'8 d'8 e'8 |
  a'4. e'8 d'8 e'8 b8 d'8 |
  \tag #'layout { e'8-. r8 r8 d''8-. r4 }
  \tag #'midi   { e'16 r16 r4 d''16 r16 r4 }
  \tag #'layout <>\< g''4( |
  \tuplet 3/2 { fis''4) \tag #'layout <>\! d'''4 a''4 } g''8 r8 r4 |
  b'8 g'8 d'8 a'8 c''8 e''8 d''4~ |
  d''8 g''4. e''4 d''4~ |
  \tag #'layout { d''8( b'8~ b'4 a'4~ a'8) r8 | }
  \tag #'midi   { d''8( b'4. a'4.) r8 | }
  d'4( g'4 d''2) |
  \tag #'layout {
    e''4 d''8 b'8 a'8 r8 r4 |
    e''4 d''8 b'8 a'8 r8 r4 |
  }
  \tag #'midi {
    e''4 d''8 b'8 a'8 r4. |
    e''4 d''8 b'8 a'8 r4. |
  }
}

fluteMusic = {
  \clef treble
  R1*15
  R1\fermata
  R1*10
  \tag #'layout <>\mf
  \melodySoloBars
  \repeat volta #closerPasses { R1*10 }
}

violinMusic = {
  \clef treble
  R1*15
  R1\fermata
  R1*10
  \tag #'layout <>\mf
  \melodySoloBars
  \repeat volta #closerPasses { R1*10 }
}

% ==========================================
% 2. FINGERED ELECTRIC BASS (MIDI vs 5-String Sheet Layout)
% ==========================================
bassMusic = {
  \clef "bass_8"
  \key c \major
  R1*2
  r2 r4 \midiFingerBassIntroGain <f, f>8-. <f, f>8-. |
  <f,, f,>8-. <f,, f,>8-. <f, f>8-. <f, f>8-. <f,, f,>8-. <f,, f,>8-. r4 |
  r2 r4 \midiFingerBassNormGain <e,, e,>8-. <e,, e,>8-. |
  r4 <e,, e,>8-. <e,, e,>8-. r2 |
  \bassTailRiffOct e,, e,
  \bassTailRiffOct d,, d,
  \bassTailRiffOct e,, e,
  R1*3
  R1\fermata
  \bassPassOneMusic
  \bassLoopMusic
  \repeat volta #closerPasses {
    \bassPassOneMusic
  }
}

bassLayout = {
  \clef "bass_8"
  \key c \major
  R1*2
  r2 r4 f8\p-.^\markup \italic "w/ sub-octaver" f8-. |
  f,8-. f,8-. f8-. f8-. f,8-. f,8-. r4 |
  r2 r4 e,8\mf-. e,8-. |
  r4 e,8-. e,8-. r2 |
  r2 r4 e,8-. e,8-. |
  r4 e,8-. e,8-. r2 |
  r2 r4 d,8-. d,8-. |
  r4 d,8-. d,8-. r2 |
  r2 r4 e,8-. e,8-. |
  r4 e,8-. e,8-. r2 |
  R1*3
  R1\fermata
  \bassPassOneLayout
  \bassLoopLayout
  \repeat volta #closerPasses {
    \bassPassOneLayout
  }
}

% ==========================================
% 3. DRUM KIT (MIDI vs PAS Hands-Up/Feet-Down Layout)
% ==========================================
drumUpper = \drummode {
  \oneVoice
  \repeat unfold 4 { hh4 r4 hh4 r4 | }
  \voiceOne
  hh8 hh8 hh8 hh8 hh8 hh8 hh8 hh8 |
  cymr4 s2. |
  \repeat unfold 2 { hh4 s2. | }
  \repeat unfold 4 { hh4 hh4 hh4 hh4 | }
  \oneVoice
  R1*3
  R1\fermata
  \voiceOne
  \repeat unfold 10 { hh8 hh8 hh8 hh8 hh8 hh8 hh8 hh8 | }
  \repeat unfold 10 { hh4 s2 hh4 | }
  \repeat volta #closerPasses {
    \repeat unfold 10 { hh8 hh8 hh8 hh8 hh8 hh8 hh8 hh8 | }
  }
}

drumLower = \drummode {
  s1*4
  \voiceTwo
  \repeat unfold 4 {
    r2 r4 bd8 bd8 |
    r4 bd8 bd8 r2 |
  }
  s1*4
  \repeat unfold 9 { bd2 sn2 | }
  bd2 r4 sn4 |
  \repeat unfold 10 { <bd sn>2. sn4 | }
  \repeat volta #closerPasses {
    \repeat unfold 10 { bd2 sn2 | }
  }
}

drumUpperLayout = \drummode {
  \oneVoice
  hh4\p r4 hh4 r4 |
  \repeat unfold 3 { hh4 r4 hh4 r4 | }
  \voiceOne
  hh8\mf hh8 hh8 hh8 hh8 hh8 hh8 hh8 |
  cymr4 r4 r2 |
  \repeat unfold 2 { hh4 r4 r2 | }
  \repeat unfold 4 { hh4 hh4 hh4 hh4 | }
  \oneVoice
  R1*3
  R1\fermata
  \voiceOne
  hh8\mf hh8 hh8 hh8 <hh sn>8 hh8 hh8 hh8 |
  \repeat unfold 8 { hh8 hh8 hh8 hh8 <hh sn>8 hh8 hh8 hh8 | }
  hh8 hh8 hh8 hh8 hh8 hh8 <hh sn>8 hh8 |
  <hh sn>4\mp r4 r4 <hh sn>4 |
  \repeat unfold 9 { <hh sn>4 r4 r4 <hh sn>4 | }
  \repeat volta #closerPasses {
    hh8\mf hh8 hh8 hh8 <hh sn>8 hh8 hh8 hh8 |
    \repeat unfold 9 { hh8 hh8 hh8 hh8 <hh sn>8 hh8 hh8 hh8 | }
  }
}

drumLowerLayout = \drummode {
  s1*4
  \voiceTwo
  \repeat unfold 4 {
    r2 r4 bd8 bd8 |
    r4 bd8 bd8 r2 |
  }
  s1*4
  \repeat unfold 10 { bd4 r4 r2 | }
  \repeat unfold 10 { bd4 r4 r2 | }
  \repeat volta #closerPasses {
    \repeat unfold 10 { bd4 r4 r2 | }
  }
}

% ==========================================
% PRINTED FULL SCORE
% ==========================================
\score {
  \removeWithTag #'midi
  <<
    \new StaffGroup <<
      \new Staff = "flute" \with {
        instrumentName = "Flute"
        shortInstrumentName = "Fl."
      } <<
        \global
        \new Voice \fluteMusic
      >>

      \new Staff = "violin" \with {
        instrumentName = "Violin"
        shortInstrumentName = "Vln."
      } <<
        \global
        \new Voice \violinMusic
      >>
    >>

    \new PianoStaff \with {
      instrumentName = "Rhodes"
      shortInstrumentName = "Rhd."
    } <<
      \new Staff = "upper" <<
        \clef treble
        \global
        \new Voice \rhodesUpperMusic
      >>
      \new Dynamics \rhodesDynamicsLayout
      \new Staff = "lower" <<
        \clef bass
        \global
        \new Voice \rhodesLowerMusic
        \new Voice \rhodesLowerPedalLine
      >>
    >>

    \new Staff = "dx7" \with {
      instrumentName = "DX7"
      shortInstrumentName = "DX7"
    } <<
      \global
      \new Voice \dxMusic
      \new Voice \dxPedalLine
    >>

    \new Staff = "bass" \with {
      instrumentName = "5-Str. Bass"
      shortInstrumentName = "Bass"
    } <<
      \global
      \new Voice \bassLayout
    >>

    \new DrumStaff \with {
      instrumentName = "Drums"
      shortInstrumentName = "Dr."
    } <<
      \global
      \new DrumVoice { \voiceOne \drumUpperLayout }
      \new DrumVoice { \voiceTwo \drumLowerLayout }
    >>
  >>
  \layout {
    \context {
      \Score
      markFormatter = #format-mark-box-alphabet
    }
    \context {
      \Staff
      \RemoveEmptyStaves
      \override VerticalAxisGroup.remove-first = ##f
    }
  }
}

% ==========================================
% MIDI OUTPUT (100% Identical to Original)
% ==========================================
\score {
  \removeWithTag #'layout
  \unfoldRepeats <<
    \new Staff = "flute" \with {
      midiInstrument = #"flute"
      midiMinimumVolume = #fluteVel
      midiMaximumVolume = #fluteVel
    } <<
      \global
      \new Voice { <>\mf \fluteMusic }
    >>

    \new Staff = "violin" \with {
      midiInstrument = #"violin"
      midiMinimumVolume = #violinVel
      midiMaximumVolume = #violinVel
    } <<
      \global
      \new Voice { <>\mf \violinMusic }
    >>

    \new PianoStaff <<
      \new Staff = "upper" \with {
        midiInstrument = #"electric piano 1"
        midiMinimumVolume = #rhodesTrebleVel
        midiMaximumVolume = #rhodesTrebleVel
      } <<
        \global
        \new Voice { <>\mf \rhodesUpperMusic }
        \new Voice \rhodesUpperPedalLine
      >>
      \new Staff = "upperBell" \with {
        midiInstrument = #"electric piano 1"
        midiMinimumVolume = #rhodesBellVel
        midiMaximumVolume = #rhodesBellVel
      } <<
        \global
        \new Voice { <>\mf \rhodesBellChannelMusic }
        \new Voice \rhodesBellChannelPedal
      >>
      \new Staff = "lower" \with {
        midiInstrument = #"electric piano 1"
        midiMinimumVolume = #rhodesBassVel
        midiMaximumVolume = #rhodesBassVel
      } <<
        \global
        \new Voice \rhodesLowerMusic
        \new Voice \rhodesLowerPedalLine
      >>
    >>

    \new Staff = "dx7" \with {
      midiInstrument = #"electric piano 2"
      midiMinimumVolume = #dxVel
      midiMaximumVolume = #dxVel
    } <<
      \global
      \new Voice { <>\mf \dxMusic }
      \new Voice \dxPedalLine
    >>

    \new Staff = "bass" \with {
      midiInstrument = #"electric bass (finger)"
      midiMinimumVolume = #fingerBassVel
      midiMaximumVolume = #fingerBassVel
    } <<
      \global
      \new Voice \bassMusic
    >>

    \new DrumStaff <<
      \global
      \new DrumVoice { <>\mf \drumUpper }
      \new DrumVoice { <>\mf \drumLower }
    >>
  >>
  \midi {
    \context {
      \Score
      midiChannelMapping = #'staff
    }
  }
}

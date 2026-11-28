\version "2.22.0"

\header {
  title = "Vistas"
  composer = "William Lupinacci"
  tagline = ##f
}

% ==========================================
% USER KNOBS (MIDI Balance & Fade)
% ==========================================
% 1.0 = default LilyPond velocity (90/127 ≈ 0.71). Max ceiling is ~1.41 (127/127).
rhodesTrebleGain    = #0.40   % Treble-register Rhodes multiplier (Intro Bars 1-12 & Pass 2 Bars 27-36)
rhodesIntroMidGain  = #0.52   % Rhodes multiplier on Bars 13-14 (louder than Bars 1-12, quieter than 15-16)
rhodesIntroEndGain  = #0.65   % Rhodes multiplier on Bars 15-16 (louder than Bars 13-14, quieter than #0.90)
rhodesLeadGain      = #1.10   % Treble Rhodes lead multiplier (Bars 17-26 & 37-46)
rhodesBoostGain     = #1.38   % Raised Treble Rhodes lead multiplier on Bars 19-20, 23-24, 39-40 & 43-44
rhodesBellGain      = #0.14   % Lowered high-octave Rhodes Treble double on Bars 19-20 & 39-40
magicDingGain       = #0.55   % High "magical ding" (beat-2 D6 on DX7 + top Rhodes) on Bar 23 & Bar 43
rhodesBassGain      = #1.30   % Bass-register Rhodes MIDI volume multiplier (Intro Bars 1-2)
fingerBassGain      = #0.0    % Fingered Electric Bass MIDI volume multiplier (0.0 = muted, 1.0 = normal)
dxGain              = #0.85   % DX7 (Bars 27-36) MIDI volume multiplier
dxBellGain          = #0.25   % Lowered DX7 double multiplier on Bars 19-20 & 39-40
descendDoubledScale = #0.75   % Volume trim on descending Rhodes + DX7 doubled melody (Bars 19-20 & Closer Bars 39-40; 1.0 = unscaled)
fluteGain           = #0.85   % Flute (Bars 27-36) MIDI volume multiplier
violinGain          = #0.5    % Violin (Bars 27-36) MIDI volume multiplier
fermataTempo        = #60     % MIDI tempo (BPM) on Bar 16 fermata pause (60 = 2x bar length before Bar 17)
passOnePasses       = #2      % Total plays of Repeat Section 1 (Bars 17-26, before Violin): 1 original + 1 repeat
closerPasses        = #2      % Total plays of Repeat Section 2 (Bars 27-46, Violin to end): 1 original + 1 repeat
fadeFloor           = #0.05   % End-of-fade MIDI expression floor for Intro Bars 5-16
quietFadeFloor      = #0.03   % End-of-fade MIDI expression floor for 8-beat fades (Bars 17-24, 27-34 & 37-44)

global = {
  \key c \major
  \time 4/4
  \tempo 4 = 120
  \tag #'midi {
    s1*15
    \tempo 4 = $(inexact->exact (round fermataTempo))
    s1
    \tempo 4 = 120
  }
}

% Computed MIDI velocity targets (clamped safely to 0.0 - 1.0)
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

% Linear 16-step MIDI Expression calculator (1.0 down to fadeFloor across 1 whole bar, Bars 5-16)
#(define (fade-val step)
   (+ fadeFloor (* (- 1.0 fadeFloor) (/ (- 15.0 step) 15.0))))

% Linear 32-step MIDI Expression calculator (1.0 down to quietFadeFloor across 8 full beats: beat 1 of bar 1 -> end of bar 2)
#(define (fade-eight-quiet-val step)
   (+ quietFadeFloor (* (- 1.0 quietFadeFloor) (/ (- 31.0 step) 31.0))))

% Resets MIDI expression to full 1.0 when a new phrase attacks after a faded bar
midiFullExpr = \tag #'midi { \set Staff.midiExpression = #1.0 }

% Overlay for whole-bar treble fades (Intro Bars 5-16): al-niente hairpin in PDF + 16-step CC11 fade in MIDI
fadeBarOverlay = {
  \tag #'layout {
    \once \override Hairpin.circled-tip = ##t
    <>\> s2. s8. s16\!
  }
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
  #{
    << \fadeBarOverlay $music >>
  #})

% 2-bar 8-Beat Quiet Fade Overlay (beat 1 of bar 1 -> end of bar 2, down to quietFadeFloor = #0.03):
% Used across Bars 17-24, Pass 2 (Violin section) Bars 27-34, and Closer Bars 37-44
fadeEightBeatsOverlay = {
  \tag #'layout {
    \once \override DynamicLineSpanner.direction = #DOWN
    <>\> s1 |
    s2. s8. s16\!
  }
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

% MIDI-only section & register volume switches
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

% Helper macro for Bars 5-12 staccato bass loop (4 eighths total per 2-bar phrase):
% Odd bar:  rest beats 1-3, then 2 staccato double-octave eighths on beat 4
% Even bar: quarter rest beat 1, 2 eighths beat 2, half rest beats 3-4
bassTailRiffOct = #(define-music-function (low high) (ly:pitch? ly:pitch?)
  #{
    r2 r4 < $low $high >8-. < $low $high >8-. |
    r4 < $low $high >8-. < $low $high >8-. r2 |
  #})

% ==========================================
% SHARED 10-BAR BLOCKS
% ==========================================
% High-octave bell-register phrases for DX7 (Bars 17-26 & Closer Bars 37-46):
% +3-4 (Bars 19-20 & 39-40) uses dxBellGain * descendDoubledScale; +7-8 (Bar 23 & 43) uses magicDingGain
dxHighBellMusic = {
  R1*2                                                 % +1-2 (silent)

  % +3-4 (Bars 19-20 & 39-40): 1 octave above lead riff, trimmed via descendDoubledScale, 8-beat quiet fade
  \midiDxBellDescendGain
  \fadeEightBeats {
    d'''8( b''8 g''8 e''8)~ e''2~ |
    e''1 |
  }

  R1*2                                                 % +5-6 (silent)

  % +7-8 (Bars 23-24 & 43-44): Louder "magical ding" (high D6 on beat 2 via magicDingGain), 8-beat quiet fade
  \midiDxDingGain
  \fadeEightBeats {
    r4 \tag #'midi <>\mf d'''4~ d'''2~ |
    d'''1 |
  }

  R1*2                                                 % +9-10 (silent)
}

% High-octave bell-register phrases for Rhodes MIDI bell channel (Bars 17-26 & Closer Bars 37-46):
% +3-4 (Bars 19-20 & 39-40) uses rhodesBellGain * descendDoubledScale; +7-8 (Bar 23 & 43) uses magicDingGain
rhodesHighBellMusic = {
  R1*2                                                 % +1-2 (silent)

  % +3-4 (Bars 19-20 & 39-40): 1 octave above lead riff, trimmed via descendDoubledScale, 8-beat quiet fade
  \midiRhodesBellDescendGain
  \fadeEightBeats {
    d'''8( b''8 g''8 e''8)~ e''2~ |
    e''1 |
  }

  R1*2                                                 % +5-6 (silent)

  % +7-8 (Bars 23-24 & 43-44): Louder "magical ding" (high D6 on beat 2 via magicDingGain), 8-beat quiet fade
  \midiRhodesDingGain
  \fadeEightBeats {
    r4 \tag #'midi <>\mf d'''4~ d'''2~ |
    d'''1 |
  }

  R1*2                                                 % +9-10 (silent)
}

highBellHitsPedal = {
  s1*2                                                 % +1-2
  s1\sustainOn |                                       % +3
  s2. s8. s16\sustainOff |                             % +4
  s1*2                                                 % +5-6
  s4 s2.\sustainOn |                                   % +7 (engages on beat 2 with D6)
  s2. s8. s16\sustainOff |                             % +8
  s1*2                                                 % +9-10
}

% Used by Rhodes & DX7 on Pass 2 / Violin Section (Bars 27-36):
% Includes the familiar 8-beat fade dynamics across Bars 27-34, holding full on Bars 35-36
rhodesLoopMusic = {
  % +1-2 (Bars 27-28): legato A4 -> G4 -> E5, 8-beat quiet fade
  \fadeEightBeats {
    a'8( g'8 e''4)~ e''2~ |
    e''1 |
  }

  % +3-4 (Bars 29-30): downward legato D5 -> B4 -> G4 -> E4, 8-beat quiet fade
  \fadeEightBeats {
    d''8( b'8 g'8 e'8)~ e'2~ |
    e'1 |
  }

  % +5-6 (Bars 31-32): legato A3 -> C4 -> E4 -> D5, 8-beat quiet fade
  \fadeEightBeats {
    a8( c'8 e'8 d''8)~ d''2~ |
    d''1 |
  }

  % +7-8 (Bars 33-34): legato B2 -> D3 -> D5, 8-beat quiet fade
  \fadeEightBeats {
    b,8( d8 d''4)~ d''2~ |
    d''1 |
  }

  % +9-10 (Bars 35-36): D major chord (D4 F#4 A4) tied across both bars at full level
  \midiFullExpr
  <d' fis' a'>1~ |
  <d' fis' a'>1 |
}

% Printed Score Layout for Rhodes Upper on Bars 17-26 AND Bars 37-46:
rhodesPassOneLayout = {
  % +1-2 (Bars 17-18 & 37-38): legato A4 -> G4 -> E5, 8-beat quiet fade
  \fadeEightBeats {
    a'8( g'8 e''4)~ e''2~ |
    e''1 |
  }

  % +3-4 (Bars 19-20 & 39-40): Both upper Rhodes voices fade across 8 beats
  \fadeEightBeats {
    <<
      \new Voice {
        \voiceOne
        d'''8( b''8 g''8 e''8)~ e''2~ |
        e''1 |
      }
      \new Voice {
        \voiceTwo
        d''8( b'8 g'8 e'8)~ e'2~ |
        e'1 |
      }
    >>
  }

  % +5-6 (Bars 21-22 & 41-42): legato A3 -> C4 -> E4 -> D5, 8-beat quiet fade
  \fadeEightBeats {
    a8( c'8 e'8 d''8)~ d''2~ |
    d''1 |
  }

  % +7-8 (Bars 23-24 & 43-44): Voice 1 = high D6 on beat 2; Voice 2 = B2 -> D3 -> D5; 8-beat quiet fade
  \fadeEightBeats {
    <<
      \new Voice {
        \voiceOne
        r4 d'''4~ d'''2~ |
        d'''1 |
      }
      \new Voice {
        \voiceTwo
        b,8( d8 d''4)~ d''2~ |
        d''1 |
      }
    >>
  }

  % +9-10 (Bars 25-26 & 45-46): regular D major chord (D4 F#4 A4), sustained across 2nd bar, no fade
  <d' fis' a'>1~ |
  <d' fis' a'>1 |
}

% MIDI Treble Rhodes Lead for Bars 17-26 AND Closer Bars 37-46:
rhodesPassOneMidi = {
  % +1-2 (Bars 17-18 & 37-38): legato A4 -> G4 -> E5, 8-beat quiet fade
  \midiRhodesLeadGain
  \fadeEightBeats {
    a'8( g'8 e''4)~ e''2~ |
    e''1 |
  }

  % +3-4 (Bars 19-20 & 39-40): Descending Treble Rhodes lead trimmed via descendDoubledScale, 8-beat quiet fade
  \midiRhodesDescendGain
  \fadeEightBeats {
    d''8( b'8 g'8 e'8)~ e'2~ |
    e'1 |
  }

  % +5-6 (Bars 21-22 & 41-42): legato A3 -> C4 -> E4 -> D5, 8-beat quiet fade
  \midiRhodesLeadGain
  \fadeEightBeats {
    a8( c'8 e'8 d''8)~ d''2~ |
    d''1 |
  }

  % +7-8 (Bars 23-24 & 43-44): Boosted Treble Rhodes lead (full rhodesBoostGain), 8-beat quiet fade
  \midiRhodesBoostGain
  \fadeEightBeats {
    b,8( d8 d''4)~ d''2~ |
    d''1 |
  }

  % +9-10 (Bars 25-26 & 45-46): regular D major chord (D4 F#4 A4), restores full level, no fade
  \midiRhodesLeadGain
  <d' fis' a'>1~ |
  <d' fis' a'>1 |
}

% Dedicated MIDI-only channel for the high-octave Rhodes bell double (Bars 17-26 & Bars 37-46)
rhodesBellChannelMusic = {
  R1*16                                                  % Bars 1-16 (Intro)
  \repeat volta #passOnePasses { \rhodesHighBellMusic }  % Repeat 1: Bars 17-26
  \repeat volta #closerPasses {                          % Repeat 2: Bars 27-46 (Violin section -> end)
    R1*10                                                % Bars 27-36 (Pass 2)
    \rhodesHighBellMusic                                 % Bars 37-46 (Closer)
  }
}

rhodesBellChannelPedal = {
  s1*16                                                  % Bars 1-16
  \repeat volta #passOnePasses { \highBellHitsPedal }    % Repeat 1: Bars 17-26
  \repeat volta #closerPasses {                          % Repeat 2: Bars 27-46
    s1*10                                                % Bars 27-36
    \highBellHitsPedal                                   % Bars 37-46
  }
}

% Sustain pedal for Pass 1, Pass 2 & Closer
loopPedal = {
  s1\sustainOn |                                         % +1
  s1 |                                                   % +2
  s1\sustainOff\sustainOn |                              % +3
  s1 |                                                   % +4
  s1\sustainOff\sustainOn |                              % +5
  s1 |                                                   % +6
  s1\sustainOff\sustainOn |                              % +7
  s1 |                                                   % +8
  s1\sustainOff\sustainOn |                              % +9
  s2. s8. s16\sustainOff |                               % +10
}

% Repeat-Section Finger Bass Melody (Bars 17-26 & Closer Bars 37-46):
bassPassOneMusic = {
  % +1-2 (Bars 17-18 & 37-38): C (reverted to original rhythm)
  <c, c>4 r4 <c, c>8 r8 r8 <c, c>8~ |
  <c, c>1 |

  % +3-4 (Bars 19-20 & 39-40): down to G (beat 1 through beat 4, re-plucks "and" of 4, holds across 2nd bar)
  <g,, g,>2.~ <g,, g,>8 <g,, g,>8~ |
  <g,, g,>1 |

  % +5-6 (Bars 21-22 & 41-42): up to A (reverted to original rhythm)
  <a,, a,>4 r4 <a,, a,>8 r8 r8 <a,, a,>8~ |
  <a,, a,>1 |

  % +7-8 (Bars 23-24 & 43-44): no bass
  R1*2

  % +9-10 (Bars 25-26 & 45-46): B (raised 1 octave), two half notes then whole note
  <b,, b,>2 <b,, b,>2 |
  <b,, b,>1 |
}

% Syncopated Finger Bass for Bars 27-36 (Pass 2 with Flute/Violin)
bassLoopMusic = {
  % 27-28: Low A up to G, down to F#, down to E, down to D, up to E;
  %        next bar mirrors rhythm (A down to E, down to D, up to E, down to B, up to D)
  <a,,, a,, a,>4. <g,, g,>8 <fis,, fis,>8 <e,, e,>8 <d,, d,>8 <e,, e,>8 |
  <a,, a,>4. <e,, e,>8 <d,, d,>8 <e,, e,>8 <b,,, b,,>8 <d,, d,>8 |

  % 29-30: Two dotted quarters + quarter note (E up to D up to G);
  %        quarter-note triplet (2 beats) + G eighth note (0.5 beats) + rests to end (1.5 beats)
  <e,, e,>4. <d, d>4. <g, g>4 |
  \tuplet 3/2 { <fis,, fis,>4 <d, d>4 <a,, a,>4 } <g,, g,>8 r8 r4 |

  % 31-32: Low C -> E -> G -> (D stacked with low C again) mirroring melody rhythm; whole-note A next bar
  <c,, c,>8 <e,, e,>8 <g,, g,>8 <c,, c, d, d>8~ <c,, c, d, d>2 |
  <a,, a,>1 |

  % 33-34: Double-octave B groove; whole-note B next bar
  <b,, b,>4. <b,, b,>8 <b,, b,>8 <b,, b,>8 <b,, b,>8 r8 |
  <b,, b,>1 |

  % 35-36: Double-octave D groove; whole-note D next bar
  <d, d>4. <d, d>8 <d, d>8 <d, d>8 <d, d>8 r8 |
  <d, d>1 |
}

% ==========================================
% 1. RHODES ELECTRIC PIANO (Upper & Lower Staves)
% ==========================================
rhodesUpperMusic = {
  % 1-2: RH enters beat 4 and holds across Bar 2 (no fade)
  \midiTrebleGain
  r2 r4 <a c' e' b'>4->~ |
  <a c' e' b'>1 |

  % 3-4: RH strikes chord on downbeat of beat 4 (quarter note) and holds across Bar 4 (no fade)
  r2 r4 <f' a' d'' c''>4->~ |
  <f' a' d'' c''>1 |

  % 5-6: e b d up to a legato down to g#, fades across Bar 6
  \midiFullExpr e'8 b'8 d''8 a''8( gis''2)~ |
  \fadeHold gis''1 |

  % 7-8: a c# f legato down to e (A4 C#5 F5 E5), fades across Bar 8
  \midiFullExpr a'8 cis''8 f''8( e''8)~ e''2~ |
  \fadeHold e''1 |

  % 9-10: g b up to e legato down to d (G4 B4 E5 D5), fades across Bar 10
  \midiFullExpr g'8 b'8 e''8( d''8)~ d''2~ |
  \fadeHold d''1 |

  % 11-12: e c a g, all downward legato into ending g (E5 C5 A4 G4), fades across Bar 12
  \midiFullExpr e''8( c''8 a'8 g'8)~ g'2~ |
  \fadeHold g'1 |

  % 13-14 (Louder than Bars 5-12, quieter than 15-16): E major chord arpeggiated (E4 G#4 B4 E5), fades across Bar 14
  \midiRhodesIntroMidGain \tag #'layout <>\mp e'8 gis'8 b'8 e''8~ e''2~ |
  \fadeHold e''1 |

  % 15-16 (Louder than Bars 13-14, quieter than #0.90): f g a d g (F4 G4 A4 D5 G5), fades across Bar 16 with fermata pause
  \midiRhodesIntroEndGain \tag #'layout <>\mf f'8 g'8 a'8 d''8 g''2~ |
  \fadeHold g''1\fermata |

  % Repeat Section 1 (Bars 17-26: up to Violin section)
  \repeat volta #passOnePasses {
    \tag #'layout \rhodesPassOneLayout
    \tag #'midi   \rhodesPassOneMidi
  }

  % Repeat Section 2 (Bars 27-46: Violin section through end of piece)
  \repeat volta #closerPasses {
    % Bars 27-36: Pass 2 / Violin Section
    \midiTrebleGain
    \rhodesLoopMusic

    % Bars 37-46: Closer
    \tag #'layout \rhodesPassOneLayout
    \tag #'midi   \rhodesPassOneMidi
  }
}

rhodesLowerMusic = {
  % 1-2: LH in bass clef (uses rhodesBassGain); C3-E3-B3 release after beat 2,
  %      while bass A2 stays finger-held through all of Bars 1-2.
  <<
    { \voiceOne \midiBassGain s8 c8[ e8 b8] r2 | s1 }
    \new Voice \with {
      midiInstrument = #"electric piano 1"
      midiMinimumVolume = #rhodesBassVel
      midiMaximumVolume = #rhodesBassVel
    } { \voiceTwo \tag #'midi <>\mf a,1~ | a,1 }
  >> \oneVoice |

  % 3-4: LH switches to treble clef (uses rhodesTrebleGain); A4-D5-C5 release
  %      after beat 2, while bottom F4 stays finger-held until beat 4 when RH enters.
  \clef treble
  <<
    { \voiceOne \midiTrebleGain s8 a'8[ d''8( c''8)] r2 }
    \new Voice \with {
      midiInstrument = #"electric piano 1"
      midiMinimumVolume = #rhodesTrebleVel
      midiMaximumVolume = #rhodesTrebleVel
    } { \voiceTwo \tag #'midi <>\mf f'2. s4 }
    \new Voice \with {
      midiInstrument = #"electric piano 1"
    } { \oneVoice s2. r4 }
  >> \oneVoice |
  R1 \clef bass |

  % 5-46: LH rests for the rest of the piece
  \midiBassGain
  R1*11
  R1\fermata
  \repeat volta #passOnePasses { R1*10 }
  \repeat volta #closerPasses { R1*20 }
}

rhodesUpperPedalLine = {
  \set Staff.pedalSustainStyle = #'mixed
  s2\sustainOn <>\sustainOff s4 s4\sustainOn |             % 1
  s1 |                                                     % 2
  s2\sustainOff\sustainOn <>\sustainOff s4 s4\sustainOn |  % 3
  s1 |                                                     % 4
  s1\sustainOff\sustainOn |                                % 5
  s1 |                                                     % 6
  s1\sustainOff\sustainOn |                                % 7
  s1 |                                                     % 8
  s1\sustainOff\sustainOn |                                % 9
  s1 |                                                     % 10
  s1\sustainOff\sustainOn |                                % 11
  s1 |                                                     % 12
  s1\sustainOff\sustainOn |                                % 13
  s1 |                                                     % 14
  s1\sustainOff\sustainOn |                                % 15
  s2. s8. s16\sustainOff |                                 % 16
  \repeat volta #passOnePasses { \loopPedal }              % 17-26 (Repeat 1)
  \repeat volta #closerPasses {                            % 27-46 (Repeat 2)
    \loopPedal
    \loopPedal
  }
}

rhodesLowerPedalLine = \rhodesUpperPedalLine

% ==========================================
% 1B. YAMAHA DX7 (8-Beat Fades on 19-20, 23-24, 27-34, 39-40 & 43-44)
% ==========================================
dxMusic = {
  \clef treble
  R1*15                 % Bars 1-15 (Intro - silent)
  R1\fermata            % Bar 16 (Fermata pause)
  \repeat volta #passOnePasses { \dxHighBellMusic }      % Repeat 1: Bars 17-26
  \repeat volta #closerPasses {                          % Repeat 2: Bars 27-46
    \midiDxNormGain
    \rhodesLoopMusic                                     % Bars 27-36 (Violin section)
    \dxHighBellMusic                                     % Bars 37-46 (Closer)
  }
}

dxPedalLine = {
  \set Staff.pedalSustainStyle = #'mixed
  s1*16                 % Bars 1-16
  \repeat volta #passOnePasses { \highBellHitsPedal }    % Repeat 1: Bars 17-26
  \repeat volta #closerPasses {                          % Repeat 2: Bars 27-46
    \loopPedal                                           % Bars 27-36
    \highBellHitsPedal                                   % Bars 37-46
  }
}

% ==========================================
% 1C. FLUTE & VIOLIN (Silent Bars 1-26 & 37-46; Play on Bars 27-36)
% ==========================================
fluteMusic = {
  \clef treble
  % Bars 1-15 (Intro), Bar 16 (Fermata pause), Repeat 1: Bars 17-26 (Silent)
  R1*15
  R1\fermata
  \repeat volta #passOnePasses { R1*10 }

  % Repeat 2: Bars 27-46 (Violin/Flute section through Closer)
  \repeat volta #closerPasses {
    % Bars 27-28: Single notes 1 octave lower
    a'4. g'8 fis'8 e'8 d'8 e'8 |
    a'4. e'8 d'8 e'8 b8 d'8 |

    % Bar 29: First two notes short staccato; final G5 is a full quarter note slurred legato into Bar 30
    \tag #'layout { e'8-. r4 d''8-. r4 }
    \tag #'midi   { e'16 r16 r4 d''16 r16 r4 }
    g''4( |

    % Bar 30: Legato arrival from Bar 29 into quarter-note triplet (2 beats) + G5 eighth + rests
    \tuplet 3/2 { fis''4) d'''4 a''4 } g''8 r8 r4 |

    % Bars 31-32 (Lowered 1 octave): 8th-note run (B4->G4->D4->A4->C5->E5), down to dotted-quarter D5 (tied),
    %             up to dotted-quarter G5, down to quarter E5, down to dotted-quarter D5 (tied into Bar 33)
    b'8 g'8 d'8 a'8 c''8 e''8 d''4~ |
    d''8 g''4. e''4 d''4~ |

    % Bar 33 (Lowered 1 octave): Legato slur across all 3 notes (tied eighth D5, dotted-quarter B4, dotted-quarter A4), eighth rest
    d''8( b'4. a'4.) r8 |

    % Bar 34 (Lowered 1 octave): Legato slur across all 3 notes (D4 -> G4 -> D5)
    d'4( g'4 d''2) |

    % Bars 35-36 (Lowered 1 octave): 4-note phrase (E5 quarter, D5 eighth, B4 eighth, A4 eighth + dotted-quarter rest)
    e''4 d''8 b'8 a'8 r4. |
    e''4 d''8 b'8 a'8 r4. |

    % Bars 37-46: Silent across Closer
    R1*10
  }
}

violinMusic = \fluteMusic

% ==========================================
% 2. FINGERED ELECTRIC BASS
% ==========================================
bassMusic = {
  \clef "bass_8"
  \key c \major

  % Bars 1-2: Audibly lowered MIDI velocity (\ppp) through Bar 4 (scaled by fingerBassGain)
  \midiFingerBassIntroGain
  \tag #'layout <>\ppp <a,,, a,,>8-. <a,,, a,,>8-. <a,,, a,,>8-. <a,,, a,,>8-. r4 <a,,, a,,>8-. <a,,, a,,>8-. |
  r4 <a,,, a,,>8-. <a,,, a,,>8-. r2 |

  % Bars 3-4: Remains at \ppp (last two eighth notes of Bar 4 replaced with quarter rest)
  r2 r4 <f, f>8-. <f, f>8-. |
  <f,, f,>8-. <f,, f,>8-. <f, f>8-. <f, f>8-. <f,, f,>8-. <f,, f,>8-. r4 |

  % Bars 5-12: Restores normal full volume (\mf) on Bar 5 entry (scaled by fingerBassGain)
  r2 r4 \midiFingerBassNormGain \tag #'layout <>\mf <e,, e,>8-. <e,, e,>8-. |
  r4 <e,, e,>8-. <e,, e,>8-. r2 |
  \bassTailRiffOct a,, a,   % Bars 7-8
  \bassTailRiffOct g,, g,   % Bars 9-10
  \bassTailRiffOct a,, a,   % Bars 11-12

  % Bars 13-16: Finger Bass removed (fermata pause on Bar 16)
  R1*3
  R1\fermata

  % Repeat 1: Bars 17-26
  \repeat volta #passOnePasses {
    \bassPassOneMusic
  }

  % Repeat 2: Bars 27-46 (Violin section syncopated groove -> Closer)
  \repeat volta #closerPasses {
    \bassLoopMusic
    \bassPassOneMusic
  }
}

% ==========================================
% 3. DRUM KIT
% ==========================================
drumUpper = \drummode {
  % Bars 1-4: Closed hi-hat on beats 1 and 3 (oneVoice since lower voice is silent)
  \oneVoice
  \repeat unfold 4 { hh4 r4 hh4 r4 | }

  % Bar 5: Closed hi-hat every eighth note above bass drum
  \voiceOne
  hh8 hh8 hh8 hh8 hh8 hh8 hh8 hh8 |

  % Bar 6: Ride cymbal on beat 1 (replaces eighth-note closed hi-hat run)
  cymr4 s2. |

  % Bars 7-8: Closed hi-hat ONLY on beat 1
  \repeat unfold 2 { hh4 s2. | }

  % Bars 9-12: Closed hi-hat every quarter note (4 bars)
  \repeat unfold 4 { hh4 hh4 hh4 hh4 | }

  % Bars 13-16: Entire drum kit silent (fermata pause on Bar 16)
  \oneVoice
  R1*3
  R1\fermata
  \voiceOne

  % Repeat 1: Bars 17-26 (Closed hi-hat every eighth note)
  \repeat volta #passOnePasses {
    \repeat unfold 10 {
      hh8 hh8 hh8 hh8 hh8 hh8 hh8 hh8 |
    }
  }

  % Repeat 2: Bars 27-46 (Violin section hi-hat on 1 & 4 + Closer eighth-note hi-hats)
  \repeat volta #closerPasses {
    % Bars 27-36: Pass 2 hi-hat on beats 1 and 4 (10 bars)
    \repeat unfold 10 {
      hh4 s2 hh4 |
    }

    % Bar 37 (Closer start): Crash cymbal + eighth-note closed hi-hats
    <cymc hh>8 hh8 hh8 hh8 hh8 hh8 hh8 hh8 |

    % Bars 38-46 (Closer): Closed hi-hat every eighth note (9 bars)
    \repeat unfold 9 {
      hh8 hh8 hh8 hh8 hh8 hh8 hh8 hh8 |
    }
  }
}

drumLower = \drummode {
  % Bars 1-4: Silent (handled cleanly by drumUpper rests)
  s1*4

  % Bars 5-12: Bass drum (`bd`) doubles every Finger Bass eighth-note hit
  \voiceTwo
  \repeat unfold 4 {
    r2 r4 bd8 bd8 |
    r4 bd8 bd8 r2 |
  }

  % Bars 13-16: Bass drum removed (handled cleanly by drumUpper rests)
  s1*4

  % Repeat 1: Bars 17-26
  \repeat volta #passOnePasses {
    % Bars 17-25: Bass drum on beat 1, Snare on beat 3 (9 bars)
    \repeat unfold 9 {
      bd2 sn2 |
    }
    % Bar 26: Bass drum on beat 1, Snare pickup on beat 4
    bd2 r4 sn4 |
  }

  % Repeat 2: Bars 27-46
  \repeat volta #closerPasses {
    % Bars 27-36: Pass 2 Kick + Snare on beat 1, Snare on beat 4 (10 bars)
    \repeat unfold 10 {
      <bd sn>2. sn4 |
    }

    % Bars 37-46 (Closer): Bass drum on beat 1, Snare on beat 3 (10 bars)
    \repeat unfold 10 {
      bd2 sn2 |
    }
  }
}

% ==========================================
% PRINTED FULL SCORE
% ==========================================
\score {
  \removeWithTag #'midi
  <<
    \new Staff = "flute" \with {
      instrumentName = "Flute"
    } <<
      \global
      \new Voice \fluteMusic
    >>

    \new Staff = "violin" \with {
      instrumentName = "Violin"
    } <<
      \global
      \new Voice \violinMusic
    >>

    \new PianoStaff \with {
      instrumentName = "Rhodes"
    } <<
      \new Staff = "upper" <<
        \clef treble
        \global
        \new Voice \rhodesUpperMusic
      >>
      \new Staff = "lower" <<
        \clef bass
        \global
        \new Voice \rhodesLowerMusic
        \new Voice \rhodesLowerPedalLine
      >>
    >>

    \new Staff = "dx7" \with {
      instrumentName = "DX7"
    } <<
      \global
      \new Voice \dxMusic
      \new Voice \dxPedalLine
    >>

    \new Staff = "bass" \with {
      instrumentName = "Finger Bass"
    } <<
      \global
      \new Voice \bassMusic
    >>

    \new DrumStaff \with {
      instrumentName = "Drums"
    } <<
      \global
      \new DrumVoice { \voiceOne \drumUpper }
      \new DrumVoice { \voiceTwo \drumLower }
    >>
  >>
  \layout { }
}

% ==========================================
% MIDI OUTPUT (Unfolds repeats automatically)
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

(define (script-fu-bildoptimierung image drawable)
  (let* (
    ; Histogramme f?r jeden RGB-Kanal analysieren
    (hist-red (gimp-drawable-histogram drawable HISTOGRAM-RED 0.0 1.0))
    (hist-green (gimp-drawable-histogram drawable HISTOGRAM-GREEN 0.0 1.0))
    (hist-blue (gimp-drawable-histogram drawable HISTOGRAM-BLUE 0.0 1.0))
    (hist-value (gimp-drawable-histogram drawable HISTOGRAM-VALUE 0.0 1.0))
    
    ; Mittelwerte extrahieren
    (mean-red (car (cdr hist-red)))
    (mean-green (car (cdr hist-green)))
    (mean-blue (car (cdr hist-blue)))
    (mean-value (car (cdr hist-value)))
    
    ; Zielwerte f?r einheitliche Farben
    (target-mean 0.5)
    (target-red 0.5)
    (target-green 0.5)
    (target-blue 0.5)
    )
    
    (gimp-image-undo-group-start image)
    
    ; 1. Levels f?r jeden Kanal einzeln strecken
    (gimp-drawable-levels-stretch drawable)
    
    ; 2. RGB-Kan?le einzeln korrigieren f?r Farbbalance
    (let* (
      (red-adjust (- target-red mean-red))
      (green-adjust (- target-green mean-green))
      (blue-adjust (- target-blue mean-blue))
      )
      
      ; Farbbalance anpassen (begrenzt auf 30 f?r Nat?rlichkeit)
      (if (> red-adjust 0.1) (set! red-adjust 30))
      (if (< red-adjust -0.1) (set! red-adjust -30))
      (if (> green-adjust 0.1) (set! green-adjust 30))
      (if (< green-adjust -0.1) (set! green-adjust -30))
      (if (> blue-adjust 0.1) (set! blue-adjust 30))
      (if (< blue-adjust -0.1) (set! blue-adjust -30))
      
      (gimp-drawable-color-balance drawable TRANSFER-MIDTONES TRUE red-adjust green-adjust blue-adjust)
    )
    
    ; 3. Belichtung korrigieren basierend auf Gesamthelligkeit
    (let* (
      (brightness-adjust 0)
      (contrast-adjust 0)
      )
      
      ; Unterbelichtung korrigieren
      (if (< mean-value 0.35) 
          (begin
            (set! brightness-adjust 0.1)
            (set! contrast-adjust 0.05)))
      
      ; ?berbelichtung korrigieren  
      (if (> mean-value 0.75)
          (begin
            (set! brightness-adjust -0.1)
            (set! contrast-adjust 0.05)))
      
      ; Normaler Bereich - nur leichten Kontrast
      (if (and (>= mean-value 0.35) (<= mean-value 0.75))
          (set! contrast-adjust 0.03))
      
      (if (not (= brightness-adjust 0))
          (gimp-drawable-brightness-contrast drawable brightness-adjust contrast-adjust))
    )
    
    ; 4. Einheitliche S?ttigung f?r professionellen Look
    (gimp-drawable-hue-saturation drawable HUE-RANGE-ALL 0 0 0.08 0)
    
    (gimp-image-undo-group-end image)
    (gimp-displays-flush)
  )
)

(script-fu-register "script-fu-bildoptimierung"
                    "Bildoptimierung"
                    "Intelligente RGB-Analyse mit Farbbalance und Belichtungskorrektur"
                    "Jomer"
                    "Jomer"
                    "2025"
                    "RGB*"
                    SF-IMAGE "Bild" 0
                    SF-DRAWABLE "Ebene" 0)

(script-fu-menu-register "script-fu-bildoptimierung" "<Image>/Farben")

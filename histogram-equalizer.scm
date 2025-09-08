(define (script-fu-histogram-equalizer image drawable)
  (let* (
    ; Detaillierte Histogramm-Analyse in Segmenten
    (hist-shadows (gimp-drawable-histogram drawable HISTOGRAM-VALUE 0.0 0.25))
    (hist-mid (gimp-drawable-histogram drawable HISTOGRAM-VALUE 0.4 0.6))
    (hist-highlights (gimp-drawable-histogram drawable HISTOGRAM-VALUE 0.75 1.0))
    (hist-full (gimp-drawable-histogram drawable HISTOGRAM-VALUE 0.0 1.0))
    
    ; RGB-Kan?le separat analysieren
    (hist-red (gimp-drawable-histogram drawable HISTOGRAM-RED 0.0 1.0))
    (hist-green (gimp-drawable-histogram drawable HISTOGRAM-GREEN 0.0 1.0))
    (hist-blue (gimp-drawable-histogram drawable HISTOGRAM-BLUE 0.0 1.0))
    
    ; SANFTE Profi-Zielwerte
    (target-mid 0.5)           ; Perfekte Mittelt?ne
    
    ; Aktuelle Werte extrahieren
    (current-mid (car (cdr hist-mid)))
    (current-overall (car (cdr hist-full)))
    
    ; RGB-Balance-Analyse
    (current-red (car (cdr hist-red)))
    (current-green (car (cdr hist-green)))
    (current-blue (car (cdr hist-blue)))
    
    ; SANFTE Profi-Anpassungen berechnen
    (mid-correction (* (- target-mid current-mid) 20))  ; Viel sanfter!
    
    ; RGB-Farbbalance f?r nat?rliche Farben (sehr sanft)
    (red-balance (* (- 0.5 current-red) 15))    ; Reduziert von 40 auf 15
    (green-balance (* (- 0.5 current-green) 15))
    (blue-balance (* (- 0.5 current-blue) 15))
    
    ; Minimaler Kontrast
    (contrast-needed 0.02)  ; Sehr sanft
    
    ; Minimale S?ttigung 
    (saturation-boost 0.03)  ; Sehr sanft
    )
    
    (gimp-image-undo-group-start image)
    
    ; 1. PROFI-SCHRITT: Optimale Tonwert-Verteilung
    (gimp-drawable-levels-stretch drawable)
    
    ; 2. PROFI-SCHRITT: Sehr sanfte Farbbalance nur in Mittelt?nen
    (gimp-drawable-color-balance drawable TRANSFER-MIDTONES TRUE 
                                 (min 20 (max -20 red-balance))     ; Begrenzt auf 20
                                 (min 20 (max -20 green-balance))
                                 (min 20 (max -20 blue-balance)))
    
    ; 3. PROFI-SCHRITT: Minimale Helligkeitskorrektur
    (let* (
      (brightness-fix (* mid-correction 0.003))  ; Noch sanfter
      )
      (if (> (abs brightness-fix) 0.02)  ; Nur wenn wirklich n?tig
          (gimp-drawable-brightness-contrast drawable 
                                             (min 0.1 (max -0.1 brightness-fix))  ; Sehr begrenzt
                                             contrast-needed))
    )
    
    ; 4. PROFI-SCHRITT: Minimale S?ttigung
    (gimp-drawable-hue-saturation drawable HUE-RANGE-ALL 0 0 saturation-boost 0)
    
    (gimp-image-undo-group-end image)
    (gimp-displays-flush)
  )
)

(script-fu-register "script-fu-histogram-equalizer"
                    "Histogram Equalizer"
                    "Sanfte professionelle Histogramm-Optimierung"
                    "Jomer"
                    "Jomer"
                    "2025"
                    "RGB*"
                    SF-IMAGE "Bild" 0
                    SF-DRAWABLE "Ebene" 0)

(script-fu-menu-register "script-fu-histogram-equalizer" "<Image>/Farben")

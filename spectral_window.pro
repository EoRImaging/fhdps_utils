;; set the periodic keyword for cases in which n_samples is even but
;; there is a single maximum (ie k=0 exists) -- this implies an asymmetric window
;; function and is correct for FFTs with even numbers of samples

function spectral_window, n_samples, type = type, periodic = periodic, $
  fractional_size = fractional_size

  type_list = ['Hann', 'Hamming', 'Blackman', 'Nutall', 'Blackman-Nutall', $
               'Blackman-Harris', 'Blackman-Harris^2', 'Kaiser3', 'Tukey']

  if n_elements(type) eq 0 then type = 'Blackman-Harris'
  wh_type = where(strlowcase(type_list) eq strlowcase(type), count_type)
  if count_type eq 0 then begin
    message, 'Spectral window type not recognized.'
  endif else begin
    type = type_list[wh_type[0]]
  endelse

  if n_samples lt 2 then message, 'n_samples must be greater than 2'

  if n_samples mod 2 eq 0 and keyword_set(periodic) then begin
    n_use = n_samples + 1
  endif else begin
    n_use = n_samples
  endelse

  cos_term1 = cos(2d*!dpi*dindgen(n_use)/(n_use-1))
  cos_term2 = cos(4d*!dpi*dindgen(n_use)/(n_use-1))
  cos_term3 = cos(6d*!dpi*dindgen(n_use)/(n_use-1))
  cos_term4 = cos(8d*!dpi*dindgen(n_use)/(n_use-1))
  
  case type of
    'Hann': window = 0.5d * (1d - cos_term1)
    'Hamming': window = 0.54d - 0.46d * cos_term1
    'Blackman': window = (1d - 0.16d)/2d - 0.5d * cos_term1 + (0.16d/2d) * cos_term2
    'Nutall': window = 0.355768d - 0.487396d * cos_term1 + 0.144232d * cos_term2 - 0.012604d * cos_term3
    'Blackman-Nutall': window = 0.3635819d - 0.4891775d * cos_term1 + 0.1365995d * cos_term2 - 0.0106411d * cos_term3
    'Blackman-Harris': window = 0.35875d - 0.48829d * cos_term1 + 0.14128d * cos_term2 - 0.01168d * cos_term3
    'Blackman-Harris^2': window = (0.35875d - 0.48829d * cos_term1 + 0.14128d * cos_term2 - 0.01168d * cos_term3)^2.
    'Kaiser3': begin
        window = BESELI( !dpi*3d * sqrt( 1d -( (2d * (dindgen(n_use)-n_use/2d) /n_use)^2d ) ),0,/DOUBLE) / BESELI(!dpi*3d,0,/DOUBLE)
     end
    'Tukey': begin
      if n_elements(fractional_size) then begin
        alpha = 1d - fractional_size
      endif else begin
        alpha = 0.5d
      endelse
      window = DBLARR(n_samples) + 1d

      edge_length = round(alpha*(n_use-1)/2.)
      if edge_length gt 0 then begin
        n_region_1 = dindgen(edge_length)
        n_region_3 = n_samples - 1 - reverse(dindgen(edge_length))
        center_length = n_samples - 2*edge_length
        if center_length gt 0 then begin
          n_region_2 = dindgen(center_length) + 1 + max(n_region_1)

          window[0:edge_length-1]=(1d /2d) * (1d + cos( !dpi*( (2d *n_region_1) / (alpha*(n_use-1d)) - 1d) ))
          window[edge_length:edge_length+center_length-1]=1d
          window[edge_length+center_length:edge_length*2+center_length-1] $
            =(1d/2d) * (1 + cos( !dpi*( (2d*n_region_3) / (alpha*(n_use-1d)) - (2d/alpha) + 1d) ))
        endif else begin
          window[0:edge_length-1]=(1d/2d) * (1d + cos( !dpi*( (2d*n_region_1) / (alpha*(n_use-1d)) - 1d) ))
          window[edge_length:edge_length*2-1] $
            =(1d/2d) * (1d + cos( !dpi*( (2d*n_region_3) / (alpha*(n_use-1d)) - (2d/alpha) + 1d) ))
         endelse
      endif

    end
  endcase

  return, window[0:n_samples-1]

end

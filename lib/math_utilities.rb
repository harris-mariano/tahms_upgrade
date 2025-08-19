module MathUtil

  # returns the next multiple of k that is greater than n
  #  i.e. roundTo 10, 4 => 12
  def roundTo n, k
    if n > 0
        (n/k.to_f).ceil * k
    elsif n < 0
        (n/k.to_f).floor * k
    else
        k
    end
  end

  # returns order of magnitude of n
  # i.e. getOrderOfMagnitude 1403 => 3
  def getOrderOfMagnitude n
    if n > 0
      (Math::log(n)/Math::log(10)).floor
    else
      0
    end
  end
end

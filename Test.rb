# MIT LICENSE - Copyright (c) Ralph Desir 2026
# Description: Testing Framework API

TEST_VERSION = '0.1.0'

PASSING  = true
FAILURE  = false
SKIPPING = true

def send_test(found_at: '', within_block: nil)
  begin
    Log.info sprintf('Running Tests :within_block => %s :found_at => %s', within_block, found_at)

    value_a = true
    value_b = yield
  rescue => e
    error_message = e.message
  ensure
    assert_true("found_at => #{found_at} within_block => #{within_block}: #{error_message}",
                value_a,
                value_b)
  end
end

def failure(message)
  Log.error(message)

  raise(message)
end

def failure?(status, message: '')
  failure(message) unless status.eql?(PASSING)
end

def skip(message, within_block: nil)
  Log.info("Skip: :within_block => #{within_block}: #{message}")

  true
end

def recover?
  status = false

  begin
    yield
  rescue
    status = true
  end

  clear_error

  status
end

def simulate_main_loop
  while true
    begin
      Renderer.refresh
    rescue
      break
    end

    yield

    begin
      Renderer.draw
    rescue
      break
    end
  end

  true
end

module Enumerable
  def constants_defined?(within: nil)
    status = nil

    self.each do |s|
      value_a = within.const_defined?(s)
      value_b = true
      status  = value_a.eql?(value_b)

      if status.eql?(false)
        failure("Constant #{s.inspect} not defined, :within => #{within}.")

        break
      end
    end

    status
  end

  def methods_defined?(within: nil)
    status = nil

    self.each do |s|
      value_a = within.respond_to?(s.to_sym)
      value_b = true
      status  = value_a.eql?(value_b)

      if status.eql?(false)
        failure("Method #{s.inspect} not defined, :within => #{within}.")

        break
      end
    end

    status
  end
end

class Object
  def bool?
    self.is_a?(TrueClass) || self.is_a?(FalseClass)
  end

  def int?
    self.is_a? Integer
  end

  def float?
    self.is_a? Float
  end

  def string?
    self.is_a? String
  end

  def symbol?
    self.is_a? Symbol
  end

  def array?
    self.is_a? Array
  end

  def hash?
    self.is_a? Hash
  end
end

class Integer
  def greater_than?(value)
    self > value
  end

  def less_than?(value)
    self < value
  end
end

class Float
  def approx?(other, epsilon = 1e-6)
    (self - other).abs < epsilon
  end
end

alias :formatted_message :sprintf

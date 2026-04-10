require 'rails_helper'

RSpec.describe User, type: :model do
  describe "validations" do
    it "is valid if email and password exist" do
      user = User.new(email: "oyen@cats.com", password: "oyen123", password_confirmation: "oyen123")
      expect(user).to be_valid
    end

    it "is invalid without an email" do
      user = User.new(password: "oyen123", password_confirmation: "oyen123")
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("can't be blank")
    end

    it "is invalid without a password" do
      user = User.new(email: "oyen@cats.com")
      expect(user).not_to be_valid
      expect(user.errors[:password]).to include("can't be blank")
    end

    it "is invalid with a password that is too short" do
      user = User.new(email: "oyen@cats.com", password: "oye12", password_confirmation: "oye12")
      expect(user).not_to be_valid
      expect(user.errors[:password]).to include("is too short (minimum is 6 characters)")
    end

    it "is invalid with a duplicate email" do
      User.create!(email: "oyen@cats.com", password: "oyen123", password_confirmation: "oyen123")
      user = User.new(email: "oyen@cats.com", password: "oyen456", password_confirmation: "oyen456")
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("has already been taken")
    end

    it "normalizes email before validation" do
      user = User.new(email: "OYEN@CATS.COM", password: "oyen123", password_confirmation: "oyen123")
      expect(user.email).to eq("oyen@cats.com")
    end
  end

  describe "has_secure_password" do
    it "authenticates with correct password" do
      user = User.create!(email: "oyen@cats.com", password: "oyen123", password_confirmation: "oyen123")
      expect(user.authenticate("oyen123")).to eq(user)
    end

    it "does not authenticate with incorrect password" do
      user = User.create!(email: "oyen@cats.com", password: "oyen123", password_confirmation: "oyen123")
      expect(user.authenticate("wrongpassword")).to be_falsey
    end
  end
end

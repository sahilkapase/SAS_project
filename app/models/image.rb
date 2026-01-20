class Image < ApplicationRecord
  belongs_to :user
  has_one_attached :picture
  
  validates :name, presence: true
  validates :picture, presence: true
  validate :picture_size

  private

  def picture_size
    if picture.attached? && picture.blob.byte_size > 3.megabytes
      errors.add(:picture, "should be less than 3MB")
    end
  end
end

class ProductsController < ApplicationController
  # ถ้าจะเพิ่ม/ลบสินค้า ต้องล็อกอินก่อน แต่ถ้าแค่เข้ามาดูหน้าแรก/ดูสินค้า ไม่ต้องล็อกอินก็ดูได้
  before_action :authenticate_user!, except: [ :index, :show ]
  before_action :set_product, only: [ :show, :edit, :update, :destroy ]
  before_action :ensure_seller!, only: [ :new, :create, :edit, :update, :destroy ]

  # หน้าแรกของเว็บไซต์ (Marketplace) แสดงสินค้าจากทุกร้านค้ารวมกัน
  def index
    @products = Product.all
  end

  # หน้าเจาะลึกรายละเอียดของสินค้าชิ้นนั้นๆ
  def show
  end

  # หน้าฟอร์มเพิ่มสินค้าใหม่
  def new
    @product = current_user.store.products.build
  end

  # ระบบบันทึกสินค้าลงคลัง
  def create
    @product = current_user.store.products.build(product_params)

    if @product.save
      redirect_to @product, notice: "เพิ่มสินค้าเข้าคลังเรียบร้อยแล้ว!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  # หน้าฟอร์มแก้ไขข้อมูลสินค้า
  def edit
    # บล็อกไม่ให้พ่อค้าแม่ค้าคนอื่นแอบมาแก้ไขสินค้าของร้านเรา
    redirect_to root_path, alert: "คุณไม่มีสิทธิ์แก้ไขสินค้านี้" unless @product.store == current_user.store
  end

  # ระบบอัปเดตข้อมูลสินค้า (เช่น เปลี่ยนราคา หรือเพิ่มจำนวนสต็อก)
  def update
    if @product.update(product_params)
      redirect_to @product, notice: "อัปเดตข้อมูลสินค้าสำเร็จ"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # ระบบลบสินค้าออกจากระบบ
  def destroy
    if @product.store == current_user.store
      @product.destroy
      redirect_to current_user.store, notice: "ลบสินค้าเรียบร้อยแล้ว"
    else
      redirect_to root_path, alert: "คุณไม่มีสิทธิ์ลบสินค้านี้"
    end
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  # ฟังก์ชันเช็กชัวร์ว่าคนที่กำลังกดปุ่มนี้ มีร้านค้าในระบบและเป็น Seller แล้วหรือยัง
  def ensure_seller!
    unless current_user.seller? && current_user.store.present?
      redirect_to root_path, alert: "เฉพาะผู้ใช้งานที่เปิดร้านค้าแล้วเท่านั้นที่เข้าถึงหน้านี้ได้"
    end
  end

  # Strong Parameters สำหรับสินค้า (ดึงมาจากตาราง products ใน ER Diagram ของคุณ)
  def product_params
    params.require(:product).permit(:name, :description, :price, :quantity, :image)
  end
end

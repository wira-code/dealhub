class StoresController < ApplicationController
  # บังคับว่าต้องล็อกอินผ่าน Devise ก่อน ถึงจะเข้าถึงแอคชันเหล่านี้ได้
  before_action :authenticate_user!
  before_action :set_store, only: [ :show, :edit, :update, :destroy ]

  # หน้าแรกของร้านค้า (Storefront)
  def show
    # ดึงสินค้าทั้งหมดที่เฉพาะร้านนี้เป็นเจ้าของมาแสดง
    @products = @store.products
  end

  # หน้าฟอร์มสมัครเปิดร้านค้าใหม่
  def new
    if current_user.store.present?
      redirect_to current_user.store, alert: "คุณมีร้านค้าในระบบอยู่แล้ว"
    else
      @store = current_user.build_store
    end
  end

  # ระบบบันทึกข้อมูลร้านค้าลงฐานข้อมูล
  def create
    @store = current_user.build_store(store_params)

    if @store.save
      # 💡 จุดสำคัญ: อัปเดตสิทธิ์ของ User คนนี้จาก buyer ให้กลายเป็น seller ทันทีที่สร้างร้านสำเร็จ!
      current_user.update(role: "seller")
      redirect_to @store, notice: "ยินดีด้วย! ร้านค้าของคุณเปิดใช้งานเรียบร้อยแล้ว"
    else
      render :new, status: :unprocessable_entity
    end
  end

  # หน้าฟอร์มแก้ไขข้อมูลร้านค้า
  def edit
    # บล็อกไม่ให้คนอื่นแอบเข้ามาแก้ข้อมูลร้านถ้าไม่ใช่เจ้าของ
    redirect_to root_path, alert: "คุณไม่มีสิทธิ์แก้ไขร้านนี้" unless @store.user == current_user
  end

  # ระบบอัปเดตข้อมูลร้านค้า
  def update
    if @store.update(store_params)
      redirect_to @store, notice: "อัปเดตข้อมูลร้านค้าเรียบร้อย"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_store
    @store = Store.find(params[:id])
  end

  # Strong Parameters: ล็อกฟิลด์ที่อนุญาตให้กรอกเข้ามาเพื่อความปลอดภัย
  def store_params
    params.require(:store).permit(:name, :address, :telephone, :image)
  end
end

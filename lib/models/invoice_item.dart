class InvoiceItem {
  double width;
  double thickness;
  double length;
  int quantity;
  double rate;

  InvoiceItem({
    this.width = 0.0,
    this.thickness = 0.0,
    this.length = 0.0,
    this.quantity = 1,
    this.rate = 0.0,
  });

  double get cft => (width * thickness * length * quantity) / 144;
  double get amount => cft * rate;
}

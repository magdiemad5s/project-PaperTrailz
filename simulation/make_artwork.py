"""Create fictional print artwork, a functional QR, and a lab-only print approval."""
import argparse
from pathlib import Path
from hashlib import sha256

import fitz
import qrcode
from reportlab.lib.colors import HexColor
from reportlab.lib.utils import ImageReader
from reportlab.pdfgen.canvas import Canvas
from service import SHORT, BASE


def poster(folder, approved):
    stem = 'Approved' if approved else 'Draft'
    filename = folder / f'{stem}.pdf'
    url = SHORT if approved else BASE + '/r/DRAFT'
    qr = qrcode.QRCode(error_correction=qrcode.constants.ERROR_CORRECT_H, box_size=12, border=4)
    qr.add_data(url)
    qr.make(fit=True)
    symbol = qr.make_image(fill_color='#102b2a', back_color='white').get_image().convert('RGB')
    if approved:
        symbol.save(folder / 'QR.png')
    page = Canvas(str(filename), pagesize=(595,842))
    page.setTitle(f'CampusHope / Textbook Fund / {stem}')
    page.setAuthor('PaperTrailz training exercise')
    green,cream,gold = '#123d34','#fcf9ee','#ffbf50'
    def text(x,y,value,size,font='Helvetica',color=cream):
        page.setFillColor(HexColor(color))
        page.setFont(font, size)
        page.drawString(x,842-y,value)
    page.setFillColor(HexColor(green))
    page.rect(0,0,595,842,fill=1,stroke=0)
    text(43,57,'CampusHope',22,'Helvetica-Bold')
    text(392,55,'UNIVERSITY CHARITY FAIR',11,'Helvetica-Bold')
    page.setStrokeColor(HexColor('#84a295'))
    page.line(43,761,552,761)
    text(43,124,'TEXTBOOK FUND',12,'Helvetica-Bold',gold)
    text(40,213,'Books for',92,'Times-Roman')
    text(40,297,'every desk',92,'Times-Italic')
    page.setFillColor(HexColor(gold))
    page.circle(428,458,93,stroke=0,fill=1)
    for x,y,width,angle,cover in [(138,297,351,-3,'#eb7951'),(78,345,320,6,'#428db6'),(185,416,322,-5,'#cce2ce')]:
        page.saveState()
        page.translate(x,y)
        page.rotate(angle)
        page.setFillColor(HexColor(cover))
        page.roundRect(0,0,width,56,21,stroke=0,fill=1)
        page.rect(width-34,0,34,56,stroke=0,fill=1)
        page.setFillColor(HexColor(cream))
        page.roundRect(18,7,width-15,42,17,stroke=0,fill=1)
        page.rect(width-40,7,44,42,stroke=0,fill=1)
        page.restoreState()
    page.setFillColor(HexColor(cream))
    page.rect(0,0,595,254,stroke=0,fill=1)
    text(43,650,'Scan to explore',31,'Helvetica-Bold',green)
    text(43,686,'the textbook fund.',31,'Helvetica-Bold',green)
    text(43,728,'Help a student borrow a course book',16,'Helvetica',green)
    text(43,750,'for the semester.',16,'Helvetica',green)
    text(43,809,'LOCAL LAB ONLY    /    FICTIONAL CAMPAIGN    /    NO PAYMENTS',9,'Helvetica-Bold',green)
    page.drawImage(ImageReader(symbol),378,44,width=174,height=174)
    page.showPage()
    page.save()
    with fitz.open(filename) as doc:
        doc[0].get_pixmap(matrix=fitz.Matrix(3,3)).save(folder / (stem+'.png'))


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('folder', type=Path)
    args = parser.parse_args()
    args.folder.mkdir(exist_ok=False, parents=True)
    poster(args.folder, True)
    poster(args.folder, False)
    digest = sha256((args.folder / 'Approved.png').read_bytes()).hexdigest()
    (args.folder / 'Approval.txt').write_text(
        'FICTIONAL PRINT APPROVAL | CampusHope textbook fund\n'
        'The print run uses Approved.png. Discard all draft versions.\n'
        f'SHA-256: {digest}\n'
        'This record was generated for a controlled exercise.\n', encoding='utf-8')

import { Component, ViewEncapsulation } from '@angular/core';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { FormsModule } from '@angular/forms';
import { SharedModule } from 'src/app/theme/shared/shared.module';

import { NzTableModule, NzTableComponent } from 'ng-zorro-antd/table';
import { NzDropDownModule } from 'ng-zorro-antd/dropdown';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSwitchModule } from 'ng-zorro-antd/switch';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputNumberModule } from 'ng-zorro-antd/input-number';
import { NzSelectModule } from 'ng-zorro-antd/select';

import * as XLSX from 'xlsx';
import * as pdfMake from 'pdfmake/build/pdfmake';
import * as pdfFonts from 'pdfmake/build/vfs_fonts';
(pdfMake as any).vfs = pdfFonts.pdfMake.vfs;
import { headerImageBase64, footerImageBase64 } from '../../default/dashboard/images';

import { ReportsService } from 'src/app/services/reports-service/reports.service';
import { ServiceService } from 'src/app/services/service-service/service.service';
import { BidderService } from 'src/app/services/bidder-service/bidder.service';
import { LogService } from 'src/app/services/logs-service/log.service';
import { AuthService } from '../../authentication/login/authService';

@Component({
  selector: 'app-offers-report-page',
  standalone: true,
  imports: [SharedModule, NzTableComponent, NzDropDownModule,
    NzTableModule, NzIconModule, NzButtonModule, NzInputModule, NzSwitchModule,
    FormsModule, NzFormModule, NzInputNumberModule, NzSelectModule,
    ReactiveFormsModule],
  templateUrl: './offers-report-page.html',
  styleUrls: ['./offers-report-page.component.scss'],
  encapsulation: ViewEncapsulation.None
})
export default class OffersReportPageComponent {
  user = '';

  // Reporte: Ofertas por servicio
  reportOffersByService: FormGroup;
  listOffersByService: any[] = [];

  // Reporte: Concursos por servicio
  reportContestsByService: FormGroup;
  listContestsByService: any[] = [];

  // Reporte: Servicios no contratados por año
  reportServicesNotContracted: FormGroup;
  listServicesNotContracted: any[] = [];

  // Reporte: Ofertas y Concursos por rango de montos
  reportOffersByMountRange: FormGroup;
  listOffersByMountRange: any[] = [];

  // Reporte: Participaciones de una empresa en concursos
  reportOffersContestParticipation: FormGroup;
  listOffersContestParticipation: any[] = [];

  serviceList: any[] = [];
  bidderList: any[] = [];

  constructor(
    private fb: FormBuilder,
    private reportsService: ReportsService,
    private serviceService: ServiceService,
    private bidderService: BidderService,
    private logService: LogService,
    private authService: AuthService
  ) {
    this.user = this.authService.getEmail();

    this.reportOffersByService = this.fb.group({
      id_service: [null, Validators.required]
    });

    this.reportContestsByService = this.fb.group({
      id_service: [null, Validators.required]
    });

    this.reportServicesNotContracted = this.fb.group({
      year: [null, Validators.required]
    });

    this.reportOffersByMountRange = this.fb.group({
      min_amount: [null, Validators.required],
      max_amount: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportOffersContestParticipation = this.fb.group({
      id_bidder: [null, Validators.required]
    });

    this.serviceService.getAllServices().subscribe(list => {
      this.serviceList = list;
    });

    this.bidderService.getAllBidders().subscribe(list => {
      this.bidderList = list;
    });
  }

  // ==================== OFERTAS POR SERVICIO ====================
  onSubmitOffersByService(): void {
    if (this.reportOffersByService.invalid) { return; }
    const sid = this.reportOffersByService.value.id_service;
    this.reportsService.getOffersByService(sid).subscribe(list => {
      this.listOffersByService = list;
    });
  }

  onClearOffersByService(): void {
    this.reportOffersByService.reset();
    this.listOffersByService = [];
  }

  exportOffersByService(format: string): void {
    if (!this.listOffersByService || this.listOffersByService.length === 0) { return; }
    const service = this.serviceList.find((s: any) => s.id_service === this.reportOffersByService.value.id_service);
    const title = `Ofertas por Servicio - ${service?.name ?? ''}`;
    const rows = this.listOffersByService.map((item: any) => ({
      'Id Oferta': item.id_OFFER,
      'Cliente': item.cliente,
      'Tipo de Oferta': item.tipo_OFERTA,
      'Estado': item.estado,
      'Honorarios': item.honorarios,
      'Período': item.period,
      'Fecha': this.formatDate(item.date_ENTRY)
    }));
    if (format === 'PDF') {
      this.exportPdfHojas(rows, title, 'Ofertas por Servicio');
    } else {
      this.exportExcel(rows, 'ofertas_por_servicio', title);
    }
  }

  // ==================== CONCURSOS POR SERVICIO ====================
  onSubmitContestsByService(): void {
    if (this.reportContestsByService.invalid) { return; }
    const sid = this.reportContestsByService.value.id_service;
    this.reportsService.getContestsByService(sid).subscribe(list => {
      this.listContestsByService = list;
    });
  }

  onClearContestsByService(): void {
    this.reportContestsByService.reset();
    this.listContestsByService = [];
  }

  exportContestsByService(format: string): void {
    if (!this.listContestsByService || this.listContestsByService.length === 0) { return; }
    const service = this.serviceList.find((s: any) => s.id_service === this.reportContestsByService.value.id_service);
    const title = `Concursos por Servicio - ${service?.name ?? ''}`;
    const rows = this.listContestsByService.map((item: any) => ({
      'Id Concurso': item.id_CONTEST,
      'Procedimiento': item.procedure_NUMBER,
      'Institución': item.institucion,
      'Tipo': item.contest_TYPE,
      'Publicación': item.publication,
      'Presupuesto': item.budget,
      'Ganador': item.ganador,
      'Año': item.contest_YEAR,
      'Fecha Adjudicación': this.formatDate(item.award_DATE)
    }));
    if (format === 'PDF') {
      this.exportPdfHojas(rows, title, 'Concursos por Servicio');
    } else {
      this.exportExcel(rows, 'concursos_por_servicio', title);
    }
  }

  // ==================== SERVICIOS NO CONTRATADOS ====================
  onSubmitServicesNotContracted(): void {
    if (this.reportServicesNotContracted.invalid) { return; }
    const year = this.reportServicesNotContracted.value.year;
    this.reportsService.getServicesNotContracted(year).subscribe(list => {
      this.listServicesNotContracted = list;
    });
  }

  onClearServicesNotContracted(): void {
    this.reportServicesNotContracted.reset();
    this.listServicesNotContracted = [];
  }

  exportServicesNotContracted(format: string): void {
    if (!this.listServicesNotContracted || this.listServicesNotContracted.length === 0) { return; }
    const title = `Servicios no Contratados ${this.reportServicesNotContracted.value.year}`;
    const rows = this.listServicesNotContracted.map((item: any) => ({
      'Id Servicio': item.id_SERVICE,
      'Servicio': item.servicio
    }));
    if (format === 'PDF') {
      this.exportPdfHojas(rows, title, 'Servicios no Contratados');
    } else {
      this.exportExcel(rows, 'servicios_no_contratados', title);
    }
  }

  // ==================== OFERTAS Y CONCURSOS POR RANGO DE MONTOS ====================
  onSubmitOffersByMountRange(): void {
    if (this.reportOffersByMountRange.invalid) { return; }
    const v = this.reportOffersByMountRange.value;
    this.reportsService.getOffersByMountRange(v.min_amount, v.max_amount, v.start_date, v.end_date).subscribe(list => {
      this.listOffersByMountRange = list;
    });
  }

  onClearOffersByMountRange(): void {
    this.reportOffersByMountRange.reset();
    this.listOffersByMountRange = [];
  }

  exportOffersByMountRange(format: string): void {
    if (!this.listOffersByMountRange || this.listOffersByMountRange.length === 0) { return; }
    const v = this.reportOffersByMountRange.value;
    const title = `Ofertas y Concursos ${v.min_amount} - ${v.max_amount}`;
    const rows = this.listOffersByMountRange.map((item: any) => ({
      'Origen': item.origen,
      'Id Registro': item.id_REGISTRO,
      'Cliente': item.cliente,
      'Tipo': item.tipo,
      'Estado': item.estado,
      'Monto': item.monto,
      'Fecha': this.formatDate(item.fecha)
    }));
    if (format === 'PDF') {
      this.exportPdfHojas(rows, title, 'Ofertas y Concursos por Rango de Montos');
    } else {
      this.exportExcel(rows, 'ofertas_y_concursos_por_rango', title);
    }
  }

  // ==================== PARTICIPACIONES EN CONCURSOS ====================
  onSubmitOffersContestParticipation(): void {
    if (this.reportOffersContestParticipation.invalid) { return; }
    const bid = this.reportOffersContestParticipation.value.id_bidder;
    this.reportsService.getOffersContestParticipation(bid).subscribe(list => {
      this.listOffersContestParticipation = list;
    });
  }

  onClearOffersContestParticipation(): void {
    this.reportOffersContestParticipation.reset();
    this.listOffersContestParticipation = [];
  }

  exportOffersContestParticipation(format: string): void {
    if (!this.listOffersContestParticipation || this.listOffersContestParticipation.length === 0) { return; }
    const bidder = this.bidderList.find((b: any) => b.id_bidder === this.reportOffersContestParticipation.value.id_bidder);
    const title = `Participaciones en Concursos - ${bidder?.name ?? ''}`;
    const rows = this.listOffersContestParticipation.map((item: any) => ({
      'Id Concurso': item.id_CONTEST,
      'Procedimiento': item.procedure_NUMBER,
      'Institución': item.institucion,
      'Presupuesto': item.presupuesto,
      'Monto Ofertado': item.monto_OFERTADO,
      'Resultado': item.resultado,
      'Fecha': this.formatDate(item.fecha)
    }));
    if (format === 'PDF') {
      this.exportPdfHojas(rows, title, 'Participaciones en Concursos');
    } else {
      this.exportExcel(rows, 'participaciones_en_concursos', title);
    }
  }

  private formatDate(value: any): string {
    if (!value) { return ''; }
    const dt = new Date(value);
    if (isNaN(dt.getTime())) { return String(value); }
    const y = dt.getFullYear();
    const m = String(dt.getMonth() + 1).padStart(2, '0');
    const d = String(dt.getDate()).padStart(2, '0');
    return `${y}-${m}-${d}`;
  }

  // ==================== EXPORTACIÓN GENÉRICA ====================
  private exportExcel(list: any[], fileName: string, title: string): void {
    const ws = XLSX.utils.json_to_sheet(list);
    const wb = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(wb, ws, title.slice(0, 31));
    XLSX.writeFile(wb, `${fileName}.xlsx`);
    this.log('Generación Reporte Excel ' + fileName);
  }

  private exportPdfHojas(list: any[], title: string, subtitle: string): void {
    const keys = list.length ? Object.keys(list[0]) : [];
    const widths = this.autoWidths(list, keys);
    const leftPad = 10;
    const docDefinition = {
      pageSize: 'LETTER',
      pageOrientation: 'landscape',
      pageMargins: [30, 30, 30, 30],
      defaultStyle: { fontSize: 8 },
      content: [
        { image: headerImageBase64, width: 600, alignment: 'center' },
        { text: title, style: 'title', alignment: 'center', margin: [0, 10, 0, 5] },
        { text: subtitle, alignment: 'center', margin: [0, 0, 0, 15] },
        {
          table: {
            headerRows: 1,
            keepWithHeaderRows: true,
            widths,
            body: list.length
              ? [
                  keys,
                  ...list.map(item => keys.map(key => {
                    const v = (item[key] === null || item[key] === undefined) ? '' : item[key];
                    return typeof v === 'string' ? this.wrapLong(v) : v;
                  }))
                ]
              : []
          },
          margin: [leftPad, 0, leftPad, 0],
          layout: {
            hLineWidth: () => 0.5,
            vLineWidth: () => 0.5,
            hLineColor: () => '#999',
            vLineColor: () => '#999',
            paddingLeft: () => 4,
            paddingRight: () => 4,
            paddingTop: () => 3,
            paddingBottom: () => 3,
            fillColor: (rowIndex: any) => (rowIndex === 0 ? '#f0f0f0' : null)
          }
        },
        { text: `Fecha de generación: ${new Date().toLocaleString()}`, alignment: 'right', margin: [0, 20, 0, 0], fontSize: 8 }
      ],
      styles: {
        title: { fontSize: 16, bold: true },
        tableHeader: { bold: true, fillColor: '#f0f0f0' }
      }
    };
    pdfMake.createPdf(docDefinition).download(`${subtitle.replace(/\s+/g, '_')}.pdf`);
    this.log('Generación Reporte PDF ' + subtitle);
  }

  private wrapLong(text: any): string {
    if (text === null || text === undefined) { return ''; }
    const s = String(text);
    if (s.length <= 10 || /\s/.test(s)) { return s; }
    return s.replace(/(.{8})/g, '$1\n');
  }

  private maxSegLen(text: any): number {
    if (text === null || text === undefined) { return 0; }
    const words = String(text).split(/\s+/);
    return words.reduce((m, w) => Math.max(m, w.length), 0);
  }

  private autoWidths(list: any[], keys: string[]): (string | number)[] {
    if (!keys.length) { return ['*']; }
    const cps = 5.5;
    const widths = keys.map(key => {
      const maxLen = Math.max(this.maxSegLen(key), ...list.map(item => {
        const v = item[key];
        return (v === null || v === undefined) ? 0 : this.maxSegLen(this.wrapLong(String(v)));
      }));
      return Math.max(30, Math.ceil(maxLen * cps) + 10);
    });
    const total = widths.reduce((a, b) => a + b, 0);
    return widths.map(w => (w / total * 100).toFixed(2) + '%');
  }

  private log(description: string): void {
    this.logService.insertLogsAsync({
      description,
      user: this.user,
      date: new Date().toISOString()
    }).subscribe();
  }
}

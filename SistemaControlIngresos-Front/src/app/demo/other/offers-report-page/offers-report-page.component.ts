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
import { ClientServiceService } from 'src/app/services/client-service/client-service.service';
import { LogService } from 'src/app/services/logs-service/log.service';
import { AuthService } from '../../authentication/login/authService';

interface ColDef {
  header: string;
  key: string;
  type: 'text' | 'money' | 'date' | 'int';
}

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
  clientList: any[] = [];

  reportBiddersByContest: FormGroup;
  listBiddersByContest: any[] = [];

  reportClientHistory: FormGroup;
  listClientHistory: any[] = [];

  reportMonthlyStats: FormGroup;
  listMonthlyStats: any[] = [];

  reportMonthlyDetail: FormGroup;
  listMonthlyDetail: any[] = [];

  monthList = [
    { value: 1, label: 'Enero' }, { value: 2, label: 'Febrero' },
    { value: 3, label: 'Marzo' }, { value: 4, label: 'Abril' },
    { value: 5, label: 'Mayo' }, { value: 6, label: 'Junio' },
    { value: 7, label: 'Julio' }, { value: 8, label: 'Agosto' },
    { value: 9, label: 'Septiembre' }, { value: 10, label: 'Octubre' },
    { value: 11, label: 'Noviembre' }, { value: 12, label: 'Diciembre' }
  ];

  constructor(
    private fb: FormBuilder,
    private reportsService: ReportsService,
    private serviceService: ServiceService,
    private bidderService: BidderService,
    private clientService: ClientServiceService,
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

    this.reportBiddersByContest = this.fb.group({
      min_mount: [null, Validators.required],
      max_mount: [null, Validators.required]
    });

    this.reportClientHistory = this.fb.group({
      id_client: [null, Validators.required]
    });

    this.reportMonthlyStats = this.fb.group({
      year: [null, Validators.required]
    });

    this.reportMonthlyDetail = this.fb.group({
      year: [null, Validators.required],
      month: [null, Validators.required]
    });

    this.serviceService.getAllServices().subscribe(list => {
      this.serviceList = list;
    });

    this.bidderService.getAllBidders().subscribe(list => {
      this.bidderList = list;
    });

    this.clientService.getAllClient().subscribe(list => {
      this.clientList = list;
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
    const defs: ColDef[] = [
      { header: 'Id Oferta', key: 'id_OFFER', type: 'int' },
      { header: 'Cliente', key: 'cliente', type: 'text' },
      { header: 'Tipo de Oferta', key: 'tipo_OFERTA', type: 'text' },
      { header: 'Estado', key: 'estado', type: 'text' },
      { header: 'Honorarios', key: 'honorarios', type: 'money' },
      { header: 'Período', key: 'period', type: 'text' },
      { header: 'Fecha', key: 'date_ENTRY', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listOffersByService, title, 'Ofertas por Servicio', 'ofertas_por_servicio');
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
    const defs: ColDef[] = [
      { header: 'Id Concurso', key: 'id_CONTEST', type: 'int' },
      { header: 'Procedimiento', key: 'procedure_NUMBER', type: 'text' },
      { header: 'Institución', key: 'institucion', type: 'text' },
      { header: 'Tipo', key: 'contest_TYPE', type: 'text' },
      { header: 'Publicación', key: 'publication', type: 'text' },
      { header: 'Presupuesto', key: 'budget', type: 'money' },
      { header: 'Ganador', key: 'ganador', type: 'text' },
      { header: 'Año', key: 'contest_YEAR', type: 'int' },
      { header: 'Fecha Adjudicación', key: 'award_DATE', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listContestsByService, title, 'Concursos por Servicio', 'concursos_por_servicio');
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
    const defs: ColDef[] = [
      { header: 'Id Servicio', key: 'id_SERVICE', type: 'int' },
      { header: 'Servicio', key: 'servicio', type: 'text' }
    ];
    this.exportReportRows(format, defs, this.listServicesNotContracted, title, 'Servicios no Contratados', 'servicios_no_contratados');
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
    const defs: ColDef[] = [
      { header: 'Origen', key: 'origen', type: 'text' },
      { header: 'Id Registro', key: 'id_REGISTRO', type: 'int' },
      { header: 'Cliente', key: 'cliente', type: 'text' },
      { header: 'Tipo', key: 'tipo', type: 'text' },
      { header: 'Estado', key: 'estado', type: 'text' },
      { header: 'Monto', key: 'monto', type: 'money' },
      { header: 'Fecha', key: 'fecha', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listOffersByMountRange, title, 'Ofertas y Concursos por Rango de Montos', 'ofertas_y_concursos_por_rango');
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
    const defs: ColDef[] = [
      { header: 'Id Concurso', key: 'id_CONTEST', type: 'int' },
      { header: 'Procedimiento', key: 'procedure_NUMBER', type: 'text' },
      { header: 'Institución', key: 'institucion', type: 'text' },
      { header: 'Presupuesto', key: 'presupuesto', type: 'money' },
      { header: 'Monto Ofertado', key: 'monto_OFERTADO', type: 'money' },
      { header: 'Resultado', key: 'resultado', type: 'text' },
      { header: 'Fecha', key: 'fecha', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listOffersContestParticipation, title, 'Participaciones en Concursos', 'participaciones_en_concursos');
  }

  // ==================== COMPETIDORES EN CONCURSOS ====================
  onSubmitBiddersByContest(): void {
    if (this.reportBiddersByContest.invalid) { return; }
    const v = this.reportBiddersByContest.value;
    this.reportsService.getBiddersByContest(v.min_mount, v.max_mount).subscribe(list => {
      this.listBiddersByContest = list;
    });
  }

  onClearBiddersByContest(): void {
    this.reportBiddersByContest.reset();
    this.listBiddersByContest = [];
  }

  exportBiddersByContest(format: string): void {
    if (!this.listBiddersByContest || this.listBiddersByContest.length === 0) { return; }
    const title = `Competidores en Concursos ${this.reportBiddersByContest.value.min_mount} - ${this.reportBiddersByContest.value.max_mount}`;
    const defs: ColDef[] = [
      { header: 'Id Concurso', key: 'id_CONTEST', type: 'int' },
      { header: 'Procedimiento', key: 'procedure_NUMBER', type: 'text' },
      { header: 'Institución', key: 'institucion', type: 'text' },
      { header: 'Presupuesto', key: 'presupuesto', type: 'money' },
      { header: 'Competidor', key: 'competidor', type: 'text' },
      { header: 'Monto Ofertado', key: 'monto_OFERTADO', type: 'money' },
      { header: 'Resultado', key: 'resultado', type: 'text' }
    ];
    this.exportReportRows(format, defs, this.listBiddersByContest, title, 'Competidores en Concursos', 'competidores_en_concursos');
  }

  // ==================== HISTORIAL DEL CLIENTE ====================
  onSubmitClientHistory(): void {
    if (this.reportClientHistory.invalid) { return; }
    const cid = this.reportClientHistory.value.id_client;
    this.reportsService.getClientHistory(cid).subscribe(list => {
      this.listClientHistory = list;
    });
  }

  onClearClientHistory(): void {
    this.reportClientHistory.reset();
    this.listClientHistory = [];
  }

  exportClientHistory(format: string): void {
    if (!this.listClientHistory || this.listClientHistory.length === 0) { return; }
    const client = this.clientList.find((c: any) => c.id_client === this.reportClientHistory.value.id_client);
    const title = `Historial del Cliente - ${client?.name ?? ''}`;
    const defs: ColDef[] = [
      { header: 'Origen', key: 'origen', type: 'text' },
      { header: 'Id Registro', key: 'id_REGISTRO', type: 'int' },
      { header: 'Detalle', key: 'detalle', type: 'text' },
      { header: 'Estado', key: 'estado', type: 'text' },
      { header: 'Monto', key: 'monto', type: 'money' },
      { header: 'Fecha', key: 'fecha', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listClientHistory, title, 'Historial del Cliente', 'historial_del_cliente');
  }

  // ==================== ESTADÍSTICAS MENSUALES ====================
  onSubmitMonthlyStats(): void {
    if (this.reportMonthlyStats.invalid) { return; }
    const year = this.reportMonthlyStats.value.year;
    this.reportsService.getMonthlyStats(year).subscribe(list => {
      this.listMonthlyStats = list;
    });
  }

  onClearMonthlyStats(): void {
    this.reportMonthlyStats.reset();
    this.listMonthlyStats = [];
  }

  exportMonthlyStats(format: string): void {
    if (!this.listMonthlyStats || this.listMonthlyStats.length === 0) { return; }
    const title = `Estadísticas Mensuales ${this.reportMonthlyStats.value.year}`;
    const defs: ColDef[] = [
      { header: 'Mes', key: 'nombre_MES', type: 'text' },
      { header: 'Unidades', key: 'unidades', type: 'int' },
      { header: 'Total Despachado', key: 'total_DESPACHADO', type: 'money' },
      { header: 'Total Aprobado', key: 'total_APROBADO', type: 'money' },
      { header: 'Total Rechazado', key: 'total_RECHAZADO', type: 'money' },
      { header: 'Total Calientes', key: 'total_CALIENTES', type: 'money' },
      { header: 'Total Pendientes', key: 'total_PENDIENTES', type: 'money' }
    ];
    this.exportReportRows(format, defs, this.listMonthlyStats, title, 'Estadísticas Mensuales', 'estadisticas_mensuales');
  }

  // ==================== DETALLE MENSUAL ====================
  onSubmitMonthlyDetail(): void {
    if (this.reportMonthlyDetail.invalid) { return; }
    const v = this.reportMonthlyDetail.value;
    this.reportsService.getMonthlyDetail(v.year, v.month).subscribe(list => {
      this.listMonthlyDetail = list;
    });
  }

  onClearMonthlyDetail(): void {
    this.reportMonthlyDetail.reset();
    this.listMonthlyDetail = [];
  }

  exportMonthlyDetail(format: string): void {
    if (!this.listMonthlyDetail || this.listMonthlyDetail.length === 0) { return; }
    const v = this.reportMonthlyDetail.value;
    const monthName = this.monthList.find(m => m.value === Number(v.month))?.label ?? v.month;
    const title = `Ofertas de ${monthName} ${v.year}`;
    const defs: ColDef[] = [
      { header: 'Id Oferta', key: 'id_OFFER', type: 'int' },
      { header: 'Cliente', key: 'cliente', type: 'text' },
      { header: 'Honorarios', key: 'honorarios', type: 'money' },
      { header: 'Tipo', key: 'tipo', type: 'text' },
      { header: 'Estado', key: 'estado', type: 'text' },
      { header: 'Período', key: 'period', type: 'text' },
      { header: 'Fecha', key: 'fecha', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listMonthlyDetail, title, 'Detalle Mensual', 'detalle_mensual');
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
  private exportReportRows(format: string, defs: ColDef[], source: any[], title: string, subtitle: string, fileName: string): void {
    if (format === 'PDF') {
      const pdfRows = source.map(item => {
        const row: any = {};
        defs.forEach(d => {
          let v = item[d.key];
          if (d.type === 'date') v = this.formatDate(v);
          if (d.type === 'money') v = this.formatMoney(v);
          row[d.header] = v;
        });
        return row;
      });
      this.exportPdfHojas(pdfRows, title, subtitle);
    } else {
      const excelRows = source.map(item => {
        const row: any = {};
        defs.forEach(d => {
          let v = item[d.key];
          if (d.type === 'date') v = this.formatDate(v);
          row[d.header] = v;
        });
        return row;
      });
      this.exportExcel(excelRows, defs.filter(d => d.type === 'money').map(d => d.header), fileName, title);
    }
  }

  private formatMoney(v: any): string {
    if (v === null || v === undefined) return '';
    const n = Number(v);
    if (isNaN(n)) return String(v);
    return n.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  }

  private exportExcel(list: any[], moneyHeaders: string[], fileName: string, title: string): void {
    const ws = XLSX.utils.json_to_sheet(list);
    ws['!cols'] = this.autoWidthsExcel(list);
    if (list.length) {
      const keys = Object.keys(list[0]);
      moneyHeaders.forEach(h => {
        const i = keys.indexOf(h);
        if (i < 0) return;
        const col = XLSX.utils.encode_col(i);
        for (let r = 1; r <= list.length; r++) {
          const cell = ws[col + r];
          if (cell && typeof cell.v === 'number') cell.z = '#,##0.00';
        }
      });
    }
    const wb = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(wb, ws, title.slice(0, 31));
    XLSX.writeFile(wb, `${fileName}.xlsx`);
    this.log('Generación Reporte Excel ' + fileName);
  }

  private autoWidthsExcel(list: any[]): any[] {
    if (!list.length) return [];
    const keys = Object.keys(list[0]);
    return keys.map(key => {
      const maxLen = Math.max(this.maxSegLen(key), ...list.map(item => {
        const v = item[key];
        return (v === null || v === undefined) ? 0 : String(v).length;
      }));
      return { wch: Math.max(10, maxLen + 2) };
    });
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
    if (/^\d[\d.,]*$/.test(s)) { return s; }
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

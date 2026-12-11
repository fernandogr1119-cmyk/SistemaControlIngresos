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
import { NzTabsModule } from 'ng-zorro-antd/tabs';

import * as XLSX from 'xlsx';
import * as pdfMake from 'pdfmake/build/pdfmake';
import * as pdfFonts from 'pdfmake/build/vfs_fonts';
import { catchError, forkJoin, of } from 'rxjs';
(pdfMake as any).vfs = pdfFonts.pdfMake.vfs;
import { headerImageBase64, footerImageBase64 } from '../../default/dashboard/images';

import { ReportsService } from 'src/app/services/reports-service/reports.service';
import { ServiceService } from 'src/app/services/service-service/service.service';
import { BidderService } from 'src/app/services/bidder-service/bidder.service';
import { ClientServiceService } from 'src/app/services/client-service/client-service.service';
import { ContestService } from 'src/app/services/contest-service/contest.service';
import { LogService } from 'src/app/services/logs-service/log.service';
import { AuthService } from '../../authentication/login/authService';

interface ColDef {
  header: string;
  key: string;
  type: 'text' | 'money' | 'date' | 'int' | 'unit';
}

interface WinSummary {
  carvajal: string;
  won: number;
  lost: number;
  participated: number;
  winPct: number;
  wonAmount: number;
  restWonAmount: number;
  totalWonAmount: number;
  amountPct: number;
  bidWonAmount: number;
  bidLostAmount: number;
}

interface PercentRow {
  grupo: string;
  cantidad: number;
  cantidadTexto: string;
  valor: number;
  valorTexto: string;
  porcentaje: number;
  porcentajeTexto: string;
}

interface CompetitorSummary {
  name: string;
  isCarvajal: boolean;
  participated: number;
  won: number;
  lost: number;
  winPct: number;
  wonAmount: number;
  lostAmount: number;
  amountPct: number;
  vsCarvajalPct: number;
}

@Component({
  selector: 'app-offers-report-page',
  standalone: true,
  imports: [SharedModule, NzTableComponent, NzDropDownModule,
    NzTableModule, NzIconModule, NzButtonModule, NzInputModule, NzSwitchModule,
    FormsModule, NzFormModule, NzInputNumberModule, NzSelectModule, NzTabsModule,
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

  // Reporte: Servicios no contratados por año (Ofertas)
  reportServicesNotContracted: FormGroup;
  listServicesNotContracted: any[] = [];

  // Reporte: Servicios no contratados por año (Concursos)
  reportServicesNotContractedContests: FormGroup;
  listServicesNotContractedContests: any[] = [];

  // Reporte: Ofertas por rango de montos
  reportOffersByMountRange: FormGroup;
  listOffersByMountRange: any[] = [];

  // Reporte: Concursos por rango de montos
  reportContestsByMountRange: FormGroup;
  listContestsByMountRange: any[] = [];

  // Reporte: Participaciones de una competencia en concursos
  reportOffersContestParticipation: FormGroup;
  listOffersContestParticipation: any[] = [];

  serviceList: any[] = [];
  bidderList: any[] = [];
  clientList: any[] = [];

  reportBiddersByContest: FormGroup;
  listBiddersByContest: any[] = [];

  // Reporte: Historial de Ofertas del Cliente
  reportClientHistory: FormGroup;
  listClientHistoryOffers: any[] = [];

  // Reporte: Historial de Concursos del Cliente
  reportClientHistoryContests: FormGroup;
  listClientHistoryContests: any[] = [];

  reportMonthlyStats: FormGroup;
  listMonthlyStats: any[] = [];

  reportMonthlyDetail: FormGroup;
  listMonthlyDetail: any[] = [];

  // Reporte: Ofertas por Estado
  reportOffersByState: FormGroup;
  listOffersByState: any[] = [];

  // Reporte: Concursos por Estado (Adjudicado / Sin adjudicar)
  reportContestsByState: FormGroup;
  listContestsByState: any[] = [];

  // Reporte: Estadísticas Mensuales de Concursos
  reportContestMonthlyStats: FormGroup;
  listContestMonthlyStats: any[] = [];

  // Reporte: Detalle Mensual de Concursos
  reportContestMonthlyDetail: FormGroup;
  listContestMonthlyDetail: any[] = [];

  // Reporte: Estadísticas de Ofertas por Sector
  reportOfferStatsBySector: FormGroup;
  listOfferStatsBySector: any[] = [];

  // Reporte: Estadísticas de Concursos por Sector
  reportContestStatsBySector: FormGroup;
  listContestStatsBySector: any[] = [];

  offerStateList = ['Aprobado', 'Rechazado', 'Pendiente', 'Caliente'];
  contestStateList = ['Adjudicado', 'Sin adjudicar'];

  // Imágenes de los gráficos mostrados en pantalla
  chartImages: { [key: string]: string } = {};

  // Resumen global de cotización (Carvajal vs resto), usado en PDF y Excel
  winSummary: WinSummary | null = null;

  // Detalle por concursante (Carvajal y resto), mostrado en pantalla y exportado
  winCompetitorRows: CompetitorSummary[] = [];

  constructor(
    private fb: FormBuilder,
    private reportsService: ReportsService,
    private serviceService: ServiceService,
    private bidderService: BidderService,
    private clientService: ClientServiceService,
    private contestService: ContestService,
    private logService: LogService,
    private authService: AuthService
  ) {
    this.user = this.authService.getEmail();

    this.reportOffersByService = this.fb.group({
      id_service: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportContestsByService = this.fb.group({
      id_service: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportServicesNotContracted = this.fb.group({
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportServicesNotContractedContests = this.fb.group({
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportOffersByMountRange = this.fb.group({
      min_amount: [null, Validators.required],
      max_amount: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportContestsByMountRange = this.fb.group({
      min_amount: [null, Validators.required],
      max_amount: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportOffersContestParticipation = this.fb.group({
      id_bidder: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportBiddersByContest = this.fb.group({
      min_mount: [null, Validators.required],
      max_mount: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportClientHistory = this.fb.group({
      id_client: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportClientHistoryContests = this.fb.group({
      id_client: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportMonthlyStats = this.fb.group({
      year: [null, Validators.required]
    });

    this.reportMonthlyDetail = this.fb.group({
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportOffersByState = this.fb.group({
      estado: ['Aprobado', Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportContestsByState = this.fb.group({
      estado: ['Adjudicado', Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportContestMonthlyStats = this.fb.group({
      year: [null, Validators.required]
    });

    this.reportContestMonthlyDetail = this.fb.group({
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportOfferStatsBySector = this.fb.group({
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportContestStatsBySector = this.fb.group({
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.serviceService.getAllServices().subscribe(list => {
      this.serviceList = list;
    });

    forkJoin({
      bidders: this.bidderService.getAllBidders(),
      rows: this.reportsService
        .getBiddersByContest(0, 999999999999, '2000-01-01', '2100-12-31')
        .pipe(catchError(() => of([])))
    }).subscribe(({ bidders, rows }) => {
      this.bidderList = bidders || [];
      this.computeWinSummary(rows || []);
    });

    this.clientService.getAllClient().subscribe(list => {
      this.clientList = list;
    });
  }

  private carvajalId(): number {
    const bidder = this.bidderList.find((b: any) => /carvajal/i.test(String(b.name || '')));
    return bidder ? Number(bidder.id_bidder) : 1;
  }

  private withCarvajalWins(list: any[], contests: any[], year: number): any[] {
    if (!contests || contests.length === 0) { return list || []; }
    const carvajalId = this.carvajalId();
    const byMonth = new Map<number, number>();
    (contests || []).forEach(c => {
      const date = String(c?.award_date ?? '').slice(0, 10);
      if (Number(c?.id_winner) === carvajalId && date.slice(0, 4) === String(year)) {
        const month = Number(date.slice(5, 7));
        if (month >= 1 && month <= 12) {
          byMonth.set(month, (byMonth.get(month) || 0) + 1);
        }
      }
    });
    return (list || []).map(row => ({ ...row, ganados: byMonth.get(Number(row.mes)) ?? 0 }));
  }

  private num(value: any): number {
    const n = Number(value);
    return isNaN(n) ? 0 : n;
  }

  /**
   * Calcula la comparación global de montos ganados:
   * Carvajal vs el resto de concursantes, con concursos ganados/perdidos.
   * Se alimenta del reporte de competencia en concursos (todas las fechas y montos).
   */
  private computeWinSummary(rows: any[]): void {
    const isCarvajal = (name: any) => /carvajal/i.test(String(name ?? ''));
    const carvajalBidder = this.bidderList.find((b: any) => isCarvajal(b?.name));
    const carvajalFallback = carvajalBidder?.name || 'Carvajal';

    interface ContestEntry { won: boolean; amount: number; }
    const byCompetitor = new Map<string, { name: string; isCarvajal: boolean; contests: Map<string, ContestEntry> }>();

    (rows || []).forEach(row => {
      const contest = String(row?.id_CONTEST ?? '');
      if (contest === '') { return; }
      const name = String(row?.competidor ?? '').trim() || 'Sin dato';
      let entry = byCompetitor.get(name);
      if (!entry) {
        entry = { name, isCarvajal: isCarvajal(name), contests: new Map<string, ContestEntry>() };
        byCompetitor.set(name, entry);
      }
      const isWin = /gana/i.test(String(row?.resultado ?? ''));
      const amount = this.num(row?.monto_OFERTADO);
      const previous = entry.contests.get(contest);
      if (!previous) {
        entry.contests.set(contest, { won: isWin, amount });
      } else if (isWin && !previous.won) {
        // Ante datos duplicados, conserva la fila donde el concursante ganó.
        entry.contests.set(contest, { won: true, amount });
      }
    });

    const raw: CompetitorSummary[] = Array.from(byCompetitor.values()).map(entry => {
      let participated = 0;
      let won = 0;
      let wonAmount = 0;
      let lostAmount = 0;
      entry.contests.forEach(contest => {
        participated++;
        if (contest.won) {
          won++;
          wonAmount += contest.amount;
        } else {
          lostAmount += contest.amount;
        }
      });
      return {
        name: entry.name,
        isCarvajal: entry.isCarvajal,
        participated,
        won,
        lost: Math.max(participated - won, 0),
        winPct: participated > 0 ? (won / participated) * 100 : 0,
        wonAmount,
        lostAmount,
        amountPct: 0,
        vsCarvajalPct: 0
      };
    });

    const totalWonAmount = raw.reduce((acc, row) => acc + row.wonAmount, 0);
    const carvajalRow = raw.find(row => row.isCarvajal) || raw.find(row => isCarvajal(row.name));
    const carvajalName = carvajalRow?.name || carvajalFallback;
    const carvajalWonAmount = carvajalRow?.wonAmount || 0;
    const carvajalWon = carvajalRow?.won || 0;
    const carvajalLost = carvajalRow?.lost || 0;
    const carvajalParticipated = carvajalRow?.participated || 0;

    this.winCompetitorRows = raw
      .map(row => ({
        ...row,
        amountPct: totalWonAmount > 0 ? (row.wonAmount / totalWonAmount) * 100 : 0,
        vsCarvajalPct: carvajalWonAmount > 0 ? (row.wonAmount / carvajalWonAmount) * 100 : 0
      }))
      .sort((a, b) => b.wonAmount - a.wonAmount || b.won - a.won || a.name.localeCompare(b.name));

    this.winSummary = {
      carvajal: carvajalName,
      won: carvajalWon,
      lost: carvajalLost,
      participated: carvajalParticipated,
      winPct: carvajalParticipated > 0 ? (carvajalWon / carvajalParticipated) * 100 : 0,
      wonAmount: carvajalWonAmount,
      restWonAmount: Math.max(totalWonAmount - carvajalWonAmount, 0),
      totalWonAmount,
      amountPct: totalWonAmount > 0 ? (carvajalWonAmount / totalWonAmount) * 100 : 0,
      bidWonAmount: carvajalWonAmount,
      bidLostAmount: carvajalRow?.lostAmount || 0
    };
    this.setWinSummaryCharts();
  }

  private setWinSummaryCharts(): void {
    const summary = this.winSummary;
    if (!summary) {
      this.chartImages['winSummary'] = '';
      this.chartImages['winBidders'] = '';
      return;
    }

    // Gráfico 1: Carvajal vs el resto (monto ganado).
    const data = [
      { etiqueta: `${summary.carvajal} (Ganados)`, valor: summary.wonAmount },
      { etiqueta: 'Resto de concursantes', valor: summary.restWonAmount }
    ].filter(row => row.valor > 0);
    const defs: ColDef[] = [
      { header: 'Ganador', key: 'etiqueta', type: 'text' },
      { header: 'Monto Ganado', key: 'valor', type: 'money' }
    ];
    this.chartImages['winSummary'] = data.length > 0
      ? (this.buildPieChart(defs, data, 'Monto Ganado: Carvajal vs Resto') ?? '')
      : '';

    // Gráfico 2: monto ganado por cada concursante (incluye siempre a Carvajal).
    const winners = this.winCompetitorRows.filter(row => row.wonAmount > 0);
    if (winners.length === 0) {
      this.chartImages['winBidders'] = '';
      return;
    }
    let top = winners.slice(0, 10);
    const carvajalRow = winners.find(row => row.isCarvajal);
    if (carvajalRow && top.indexOf(carvajalRow) < 0) {
      top = [...winners.slice(0, 9), carvajalRow];
    }
    this.chartImages['winBidders'] = this.buildBarChart(
      top.map(row => ({ label: row.name, value: row.wonAmount, highlight: row.isCarvajal })),
      'Monto Ganado por Concursante'
    ) ?? '';
  }

  private buildPercentRows(defs: ColDef[], source: any[], labelKey?: string): PercentRow[] {
    const series = this.buildChartSeries(defs, source, labelKey);
    const total = series.data.reduce((acc, row) => acc + row.valor, 0);
    // Cantidad de registros por grupo (ej.: 51 aprobados, 3 rechazados).
    const labelDef = (labelKey ? defs.find(d => d.key === labelKey) : undefined)
      || defs.find(d => d.type === 'text')
      || defs[0];
    const counts = new Map<string, number>();
    (source || []).forEach(item => {
      const raw = item?.[labelDef.key];
      const label = (raw === null || raw === undefined || String(raw).trim() === '') ? 'Sin dato' : String(raw).trim();
      counts.set(label, (counts.get(label) || 0) + 1);
    });
    return series.data.map(row => {
      const porcentaje = total > 0 ? (row.valor / total) * 100 : 0;
      const valueType = series.defs[1]?.type;
      const cantidad = counts.get(row.etiqueta) || 0;
      return {
        grupo: row.etiqueta,
        cantidad,
        cantidadTexto: String(cantidad),
        valor: row.valor,
        valorTexto: valueType === 'money' ? this.formatMoney(row.valor) : String(Math.round(row.valor)),
        porcentaje,
        porcentajeTexto: `${porcentaje.toFixed(1)}%`
      };
    });
  }

  private winSummaryRows(): Array<{ concepto: string; valor: number; texto: string }> {
    const s = this.winSummary;
    if (!s) { return []; }
    return [
      { concepto: `Concursos disputados por ${s.carvajal}`, valor: s.participated, texto: String(s.participated) },
      { concepto: 'Concursos ganados', valor: s.won, texto: String(s.won) },
      { concepto: 'Concursos perdidos', valor: s.lost, texto: String(s.lost) },
      { concepto: '% de concursos ganados', valor: s.winPct, texto: `${s.winPct.toFixed(1)}%` },
      { concepto: `Monto ganado por ${s.carvajal}`, valor: s.wonAmount, texto: this.formatMoney(s.wonAmount) },
      { concepto: 'Monto ganado por el resto de concursantes', valor: s.restWonAmount, texto: this.formatMoney(s.restWonAmount) },
      { concepto: 'Monto total ganado', valor: s.totalWonAmount, texto: this.formatMoney(s.totalWonAmount) },
      { concepto: `% del monto ganado por ${s.carvajal}`, valor: s.amountPct, texto: `${s.amountPct.toFixed(1)}%` },
      { concepto: 'Monto ofertado en concursos ganados', valor: s.bidWonAmount, texto: this.formatMoney(s.bidWonAmount) },
      { concepto: 'Monto ofertado en concursos perdidos', valor: s.bidLostAmount, texto: this.formatMoney(s.bidLostAmount) }
    ];
  }

  private setChart(key: string, source: any[], labelKey: string, labelHeader: string, title: string, unitKey?: string): void {
    const defs: ColDef[] = [
      { header: labelHeader, key: labelKey, type: 'text' },
      { header: unitKey ? 'Valor' : 'Cantidad', key: unitKey || '__count', type: unitKey ? 'unit' : 'int' }
    ];
    const series = this.buildChartSeries(defs, source, labelKey, unitKey);
    this.chartImages[key] = this.buildPieChart(series.defs, series.data, title) ?? '';
  }

  private buildChartSeries(defs: ColDef[], source: any[], labelKey?: string, valueKey?: string): { defs: ColDef[]; data: any[] } {
    const labelDef = (labelKey ? defs.find(d => d.key === labelKey) : undefined)
      || defs.find(d => d.type === 'text')
      || defs[0];
    const valueDef = (valueKey ? defs.find(d => d.key === valueKey) : undefined)
      || defs.find(d => d.type === 'unit')
      || defs.find(d => d.type === 'money');

    const grouped = new Map<string, number>();
    (source || []).forEach(item => {
      const raw = item?.[labelDef.key];
      const label = (raw === null || raw === undefined || String(raw).trim() === '') ? 'Sin dato' : String(raw).trim();
      const value = valueDef && valueDef.type !== 'text' ? this.num(item?.[valueDef.key]) : 1;
      grouped.set(label, (grouped.get(label) || 0) + value);
    });

    const data = Array.from(grouped, ([etiqueta, valor]) => ({ etiqueta, valor }))
      .filter(r => r.valor !== 0)
      .sort((a, b) => b.valor - a.valor);

    return {
      defs: [
        { header: labelDef.header, key: 'etiqueta', type: 'text' },
        { header: valueDef?.header ?? 'Cantidad', key: 'valor', type: valueDef?.type ?? 'int' }
      ],
      data
    };
  }

  private clearChart(key: string): void {
    this.chartImages[key] = '';
  }

  // ==================== OFERTAS POR SERVICIO ====================
  onSubmitOffersByService(): void {
    if (!this.validate(this.reportOffersByService)) { return; }
    const v = this.reportOffersByService.value;
    this.reportsService.getOffersByService(v.id_service, v.start_date, v.end_date).subscribe(list => {
      this.listOffersByService = list;
      this.setChart('offersByService', this.listOffersByService, 'estado', 'Estado', 'Ofertas por Servicio');
    });
  }

  onClearOffersByService(): void {
    this.reportOffersByService.reset();
    this.listOffersByService = [];
    this.clearChart('offersByService');
  }

  exportOffersByService(format: string): void {
    if (!this.listOffersByService || this.listOffersByService.length === 0) { return; }
    const service = this.serviceList.find((s: any) => s.id_service === this.reportOffersByService.value.id_service);
    const title = `Ofertas por Servicio - ${service?.name ?? ''}`;
    const defs: ColDef[] = [
      { header: 'Id Oferta', key: 'id_OFFER', type: 'int' },
      { header: 'Cliente', key: 'cliente', type: 'text' },
      { header: 'Clasificación', key: 'tipo_OFERTA', type: 'text' },
      { header: 'Estado', key: 'estado', type: 'text' },
      { header: 'Honorarios', key: 'honorarios', type: 'money' },
      { header: 'Período', key: 'period', type: 'text' },
      { header: 'Firma', key: 'socio_NAME', type: 'text' },
      { header: 'Fecha', key: 'date_ENTRY', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listOffersByService, title, 'Ofertas por Servicio', 'ofertas_por_servicio', 'estado');
  }

  // ==================== CONCURSOS POR SERVICIO ====================
  onSubmitContestsByService(): void {
    if (!this.validate(this.reportContestsByService)) { return; }
    const v = this.reportContestsByService.value;
    this.reportsService.getContestsByService(v.id_service, v.start_date, v.end_date).subscribe(list => {
      this.listContestsByService = list;
      this.setChart('contestsByService', this.listContestsByService, 'ganador', 'Ganador', 'Concursos por Servicio');
    });
  }

  onClearContestsByService(): void {
    this.reportContestsByService.reset();
    this.listContestsByService = [];
    this.clearChart('contestsByService');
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
      { header: 'Origen', key: 'publication', type: 'text' },
      { header: 'Presupuesto', key: 'budget', type: 'money' },
      { header: 'Ganador', key: 'ganador', type: 'text' },
      { header: 'Año', key: 'contest_YEAR', type: 'int' },
      { header: 'Fecha Adjudicación', key: 'award_DATE', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listContestsByService, title, 'Concursos por Servicio', 'concursos_por_servicio', 'ganador');
  }

  // ==================== SERVICIOS NO CONTRATADOS ====================
  onSubmitServicesNotContracted(): void {
    if (!this.validate(this.reportServicesNotContracted)) { return; }
    const v = this.reportServicesNotContracted.value;
    this.reportsService.getServicesNotContracted(v.start_date, v.end_date, 'ofertas').subscribe(list => {
      this.listServicesNotContracted = list;
      this.setChart('servicesNotContracted', this.listServicesNotContracted, 'servicio', 'Servicio', 'Servicios no Contratados en Ofertas', 'registros');
    });
  }

  onClearServicesNotContracted(): void {
    this.reportServicesNotContracted.reset();
    this.listServicesNotContracted = [];
    this.clearChart('servicesNotContracted');
  }

  exportServicesNotContracted(format: string): void {
    if (!this.listServicesNotContracted || this.listServicesNotContracted.length === 0) { return; }
    const v = this.reportServicesNotContracted.value;
    const title = `Servicios no Contratados en Ofertas ${this.formatDate(v.start_date)} al ${this.formatDate(v.end_date)}`;
    const defs: ColDef[] = [
      { header: 'Id Servicio', key: 'id_SERVICE', type: 'int' },
      { header: 'Servicio', key: 'servicio', type: 'text' },
      { header: 'Ofertas Rechazadas', key: 'registros', type: 'unit' },
      { header: 'Monto', key: 'monto', type: 'money' }
    ];
    this.exportReportRows(format, defs, this.listServicesNotContracted, title, 'Servicios no Contratados (Ofertas Rechazadas)', 'servicios_no_contratados_ofertas', 'servicio');
  }

  // ==================== SERVICIOS NO CONTRATADOS EN CONCURSOS ====================
  onSubmitServicesNotContractedContests(): void {
    if (!this.validate(this.reportServicesNotContractedContests)) { return; }
    const v = this.reportServicesNotContractedContests.value;
    this.reportsService.getServicesNotContracted(v.start_date, v.end_date, 'concursos').subscribe(list => {
      this.listServicesNotContractedContests = list;
      this.setChart('servicesNotContractedContests', this.listServicesNotContractedContests, 'servicio', 'Servicio', 'Servicios no Contratados en Concursos', 'registros');
    });
  }

  onClearServicesNotContractedContests(): void {
    this.reportServicesNotContractedContests.reset();
    this.listServicesNotContractedContests = [];
    this.clearChart('servicesNotContractedContests');
  }

  exportServicesNotContractedContests(format: string): void {
    if (!this.listServicesNotContractedContests || this.listServicesNotContractedContests.length === 0) { return; }
    const v = this.reportServicesNotContractedContests.value;
    const title = `Servicios no Contratados en Concursos ${this.formatDate(v.start_date)} al ${this.formatDate(v.end_date)}`;
    const defs: ColDef[] = [
      { header: 'Id Servicio', key: 'id_SERVICE', type: 'int' },
      { header: 'Servicio', key: 'servicio', type: 'text' },
      { header: 'Concursos sin Adjudicar', key: 'registros', type: 'unit' },
      { header: 'Monto', key: 'monto', type: 'money' }
    ];
    this.exportReportRows(format, defs, this.listServicesNotContractedContests, title, 'Servicios no Contratados (Concursos sin Adjudicar)', 'servicios_no_contratados_concursos', 'servicio');
  }

  // ==================== OFERTAS POR RANGO DE MONTOS ====================
  onSubmitOffersByMountRange(): void {
    if (!this.validate(this.reportOffersByMountRange)) { return; }
    const v = this.reportOffersByMountRange.value;
    this.reportsService.getOffersByMountRange(v.min_amount, v.max_amount, v.start_date, v.end_date).subscribe(list => {
      this.listOffersByMountRange = list.filter(x => (x.origen || '').toUpperCase() === 'OFERTA');
      this.setChart('offersByMountRange', this.listOffersByMountRange, 'estado', 'Estado', 'Ofertas por Rango de Montos');
    });
  }

  onClearOffersByMountRange(): void {
    this.reportOffersByMountRange.reset();
    this.listOffersByMountRange = [];
    this.clearChart('offersByMountRange');
  }

  exportOffersByMountRange(format: string): void {
    if (!this.listOffersByMountRange || this.listOffersByMountRange.length === 0) { return; }
    const v = this.reportOffersByMountRange.value;
    const title = `Ofertas por Rango de Montos ${v.min_amount} - ${v.max_amount}`;
    const defs: ColDef[] = [
{ header: 'Id Oferta', key: 'id_REGISTRO', type: 'int' },
      { header: 'Cliente', key: 'cliente', type: 'text' },
      { header: 'Clasificación', key: 'tipo', type: 'text' },
      { header: 'Estado', key: 'estado', type: 'text' },
      { header: 'Firma', key: 'socio_NAME', type: 'text' },
      { header: 'Monto', key: 'monto', type: 'money' },
      { header: 'Fecha', key: 'fecha', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listOffersByMountRange, title, 'Ofertas por Rango de Montos', 'ofertas_por_rango', 'estado');
  }

  // ==================== CONCURSOS POR RANGO DE MONTOS ====================
  onSubmitContestsByMountRange(): void {
    if (!this.validate(this.reportContestsByMountRange)) { return; }
    const v = this.reportContestsByMountRange.value;
    this.reportsService.getOffersByMountRange(v.min_amount, v.max_amount, v.start_date, v.end_date).subscribe(list => {
      this.listContestsByMountRange = list.filter(x => (x.origen || '').toUpperCase() === 'CONCURSO');
      this.setChart('contestsByMountRange', this.listContestsByMountRange, 'tipo', 'Ganador', 'Concursos por Rango de Montos');
    });
  }

  onClearContestsByMountRange(): void {
    this.reportContestsByMountRange.reset();
    this.listContestsByMountRange = [];
    this.clearChart('contestsByMountRange');
  }

  exportContestsByMountRange(format: string): void {
    if (!this.listContestsByMountRange || this.listContestsByMountRange.length === 0) { return; }
    const v = this.reportContestsByMountRange.value;
    const title = `Concursos por Rango de Montos ${v.min_amount} - ${v.max_amount}`;
    const defs: ColDef[] = [
      { header: 'Id Concurso', key: 'id_REGISTRO', type: 'int' },
      { header: 'Institución', key: 'cliente', type: 'text' },
      { header: 'Ganador', key: 'tipo', type: 'text' },
      { header: 'Monto', key: 'monto', type: 'money' },
      { header: 'Fecha', key: 'fecha', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listContestsByMountRange, title, 'Concursos por Rango de Montos', 'concursos_por_rango', 'tipo');
  }

  // ==================== PARTICIPACIONES EN CONCURSOS ====================
  onSubmitOffersContestParticipation(): void {
    if (!this.validate(this.reportOffersContestParticipation)) { return; }
    const v = this.reportOffersContestParticipation.value;
    this.reportsService.getOffersContestParticipation(v.id_bidder, v.start_date, v.end_date).subscribe(list => {
      this.listOffersContestParticipation = list;
      this.setChart('offersContestParticipation', this.listOffersContestParticipation, 'resultado', 'Resultado', 'Participaciones en Concursos');
    });
  }

  onClearOffersContestParticipation(): void {
    this.reportOffersContestParticipation.reset();
    this.listOffersContestParticipation = [];
    this.clearChart('offersContestParticipation');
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
    this.exportReportRows(format, defs, this.listOffersContestParticipation, title, 'Participaciones en Concursos', 'participaciones_en_concursos', 'resultado');
  }

  // ==================== COMPETIDORES EN CONCURSOS ====================
  onSubmitBiddersByContest(): void {
    if (!this.validate(this.reportBiddersByContest)) { return; }
    const v = this.reportBiddersByContest.value;
    this.reportsService.getBiddersByContest(v.min_mount, v.max_mount, v.start_date, v.end_date).subscribe(list => {
      this.listBiddersByContest = list;
      this.setChart('biddersByContest', this.listBiddersByContest, 'competidor', 'Competencia', 'Competencia en Concursos');
    });
  }

  onClearBiddersByContest(): void {
    this.reportBiddersByContest.reset();
    this.listBiddersByContest = [];
    this.clearChart('biddersByContest');
  }

  exportBiddersByContest(format: string): void {
    if (!this.listBiddersByContest || this.listBiddersByContest.length === 0) { return; }
    const title = `Competencia en Concursos ${this.reportBiddersByContest.value.min_mount} - ${this.reportBiddersByContest.value.max_mount}`;
    const defs: ColDef[] = [
      { header: 'Id Concurso', key: 'id_CONTEST', type: 'int' },
      { header: 'Procedimiento', key: 'procedure_NUMBER', type: 'text' },
      { header: 'Institución', key: 'institucion', type: 'text' },
      { header: 'Presupuesto', key: 'presupuesto', type: 'money' },
      { header: 'Competencia', key: 'competidor', type: 'text' },
      { header: 'Monto Ofertado', key: 'monto_OFERTADO', type: 'money' },
      { header: 'Resultado', key: 'resultado', type: 'text' }
    ];
    this.exportReportRows(format, defs, this.listBiddersByContest, title, 'Competencia en Concursos', 'competencia_en_concursos', 'competidor');
  }

  // ==================== HISTORIAL DE OFERTAS DEL CLIENTE ====================
  onSubmitClientHistory(): void {
    if (!this.validate(this.reportClientHistory)) { return; }
    const v = this.reportClientHistory.value;
    this.reportsService.getClientHistory(v.id_client, v.start_date, v.end_date).subscribe(list => {
      this.listClientHistoryOffers = list.filter(x => (x.origen || '').toUpperCase() === 'OFERTA');
      this.setChart('clientHistory', this.listClientHistoryOffers, 'estado', 'Estado', 'Historial de Ofertas del Cliente');
    });
  }

  onClearClientHistory(): void {
    this.reportClientHistory.reset();
    this.listClientHistoryOffers = [];
    this.clearChart('clientHistory');
  }

  exportClientHistory(format: string): void {
    if (!this.listClientHistoryOffers || this.listClientHistoryOffers.length === 0) { return; }
    const client = this.clientList.find((c: any) => c.id_client === this.reportClientHistory.value.id_client);
    const title = `Historial de Ofertas del Cliente - ${client?.name ?? ''}`;
    const defs: ColDef[] = [
      { header: 'Id Oferta', key: 'id_REGISTRO', type: 'int' },
      { header: 'Clasificación', key: 'detalle', type: 'text' },
      { header: 'Estado', key: 'estado', type: 'text' },
      { header: 'Firma', key: 'socio_NAME', type: 'text' },
      { header: 'Monto', key: 'monto', type: 'money' },
      { header: 'Fecha', key: 'fecha', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listClientHistoryOffers, title, 'Historial de Ofertas', 'historial_de_ofertas', 'estado');
  }

  // ==================== HISTORIAL DE CONCURSOS DEL CLIENTE ====================
  onSubmitClientHistoryContests(): void {
    if (!this.validate(this.reportClientHistoryContests)) { return; }
    const v = this.reportClientHistoryContests.value;
    this.reportsService.getClientHistory(v.id_client, v.start_date, v.end_date).subscribe(list => {
      this.listClientHistoryContests = list.filter(x => (x.origen || '').toUpperCase() === 'CONCURSO');
      this.setChart('clientHistoryContests', this.listClientHistoryContests, 'estado', 'Estado', 'Historial de Concursos del Cliente');
    });
  }

  onClearClientHistoryContests(): void {
    this.reportClientHistoryContests.reset();
    this.listClientHistoryContests = [];
    this.clearChart('clientHistoryContests');
  }

  exportClientHistoryContests(format: string): void {
    if (!this.listClientHistoryContests || this.listClientHistoryContests.length === 0) { return; }
    const client = this.clientList.find((c: any) => c.id_client === this.reportClientHistoryContests.value.id_client);
    const title = `Historial de Concursos del Cliente - ${client?.name ?? ''}`;
    const defs: ColDef[] = [
      { header: 'Id Concurso', key: 'id_REGISTRO', type: 'int' },
      { header: 'Procedimiento', key: 'detalle', type: 'text' },
      { header: 'Estado', key: 'estado', type: 'text' },
      { header: 'Monto', key: 'monto', type: 'money' },
      { header: 'Fecha', key: 'fecha', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listClientHistoryContests, title, 'Historial de Concursos', 'historial_de_concursos', 'estado');
  }

  // ==================== ESTADÍSTICAS MENSUALES ====================
  onSubmitMonthlyStats(): void {
    if (!this.validate(this.reportMonthlyStats)) { return; }
    const v = this.reportMonthlyStats.value;
    this.reportsService.getMonthlyStats(v.year).subscribe(list => {
      this.listMonthlyStats = list;
      this.setChart('monthlyStats', this.listMonthlyStats, 'nombre_MES', 'Mes', 'Estadísticas Mensuales', 'unidades');
    });
  }

  onClearMonthlyStats(): void {
    this.reportMonthlyStats.reset();
    this.listMonthlyStats = [];
    this.clearChart('monthlyStats');
  }

  exportMonthlyStats(format: string): void {
    if (!this.listMonthlyStats || this.listMonthlyStats.length === 0) { return; }
    const v = this.reportMonthlyStats.value;
    const title = `Estadísticas Mensuales ${v.year}`;
    const defs: ColDef[] = [
      { header: 'Mes', key: 'nombre_MES', type: 'text' },
      { header: 'Unidades', key: 'unidades', type: 'unit' },
      { header: 'Total Despachado', key: 'total_DESPACHADO', type: 'money' },
      { header: 'Total Aprobado', key: 'total_APROBADO', type: 'money' },
      { header: 'Total Rechazado', key: 'total_RECHAZADO', type: 'money' },
      { header: 'Total Calientes', key: 'total_CALIENTES', type: 'money' },
      { header: 'Total Pendientes', key: 'total_PENDIENTES', type: 'money' }
    ];
    this.exportReportRows(format, defs, this.listMonthlyStats, title, 'Estadísticas Mensuales', 'estadisticas_mensuales', 'nombre_MES');
  }

  // ==================== DETALLE MENSUAL ====================
  onSubmitMonthlyDetail(): void {
    if (!this.validate(this.reportMonthlyDetail)) { return; }
    const v = this.reportMonthlyDetail.value;
    this.reportsService.getMonthlyDetail(v.start_date, v.end_date).subscribe(list => {
      this.listMonthlyDetail = list;
      this.setChart('monthlyDetail', this.listMonthlyDetail, 'estado', 'Estado', 'Detalle Mensual de Ofertas');
    });
  }

  onClearMonthlyDetail(): void {
    this.reportMonthlyDetail.reset();
    this.listMonthlyDetail = [];
    this.clearChart('monthlyDetail');
  }

  exportMonthlyDetail(format: string): void {
    if (!this.listMonthlyDetail || this.listMonthlyDetail.length === 0) { return; }
    const v = this.reportMonthlyDetail.value;
    const title = `Ofertas por Rango de Fechas ${this.formatDate(v.start_date)} al ${this.formatDate(v.end_date)}`;
    const defs: ColDef[] = [
      { header: 'Id Oferta', key: 'id_OFFER', type: 'int' },
      { header: 'Cliente', key: 'cliente', type: 'text' },
      { header: 'Honorarios', key: 'honorarios', type: 'money' },
      { header: 'Clasificación', key: 'tipo', type: 'text' },
      { header: 'Estado', key: 'estado', type: 'text' },
      { header: 'Período', key: 'period', type: 'text' },
      { header: 'Firma', key: 'socio_NAME', type: 'text' },
      { header: 'Fecha', key: 'fecha', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listMonthlyDetail, title, 'Detalle Mensual', 'detalle_mensual', 'estado');
  }

  // ==================== OFERTAS POR ESTADO ====================
  onSubmitOffersByState(): void {
    if (!this.validate(this.reportOffersByState)) { return; }
    const v = this.reportOffersByState.value;
    this.reportsService.getOffersByState(v.estado, v.start_date, v.end_date).subscribe(list => {
      this.listOffersByState = list;
      this.setChart('offersByState', this.listOffersByState, 'cliente', 'Cliente', 'Ofertas por Estado');
    });
  }

  onClearOffersByState(): void {
    this.reportOffersByState.reset({ estado: 'Aprobado', start_date: null, end_date: null });
    this.listOffersByState = [];
    this.clearChart('offersByState');
  }

  exportOffersByState(format: string): void {
    if (!this.listOffersByState || this.listOffersByState.length === 0) { return; }
    const estado = this.reportOffersByState.value.estado;
    const title = `Ofertas ${estado}`;
    const defs: ColDef[] = [
      { header: 'Id Oferta', key: 'id_OFFER', type: 'int' },
      { header: 'Cliente', key: 'cliente', type: 'text' },
      { header: 'Clasificación', key: 'clasificacion', type: 'text' },
      { header: 'Estado', key: 'estado', type: 'text' },
      { header: 'Honorarios', key: 'honorarios', type: 'money' },
      { header: 'Período', key: 'period', type: 'text' },
      { header: 'Firma', key: 'socio_NAME', type: 'text' },
      { header: 'Fecha', key: 'date_ENTRY', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listOffersByState, title, 'Ofertas por Estado', 'ofertas_por_estado', 'cliente');
  }

  // ==================== CONCURSOS POR ESTADO ====================
  onSubmitContestsByState(): void {
    if (!this.validate(this.reportContestsByState)) { return; }
    const v = this.reportContestsByState.value;
    this.reportsService.getContestsByState(v.estado, v.start_date, v.end_date).subscribe(list => {
      this.listContestsByState = list;
      this.setChart('contestsByState', this.listContestsByState, 'ganador', 'Ganador', 'Concursos por Estado');
    });
  }

  onClearContestsByState(): void {
    this.reportContestsByState.reset({ estado: 'Adjudicado', start_date: null, end_date: null });
    this.listContestsByState = [];
    this.clearChart('contestsByState');
  }

  exportContestsByState(format: string): void {
    if (!this.listContestsByState || this.listContestsByState.length === 0) { return; }
    const estado = this.reportContestsByState.value.estado;
    const title = `Concursos ${estado}`;
    const defs: ColDef[] = [
      { header: 'Id Concurso', key: 'id_CONTEST', type: 'int' },
      { header: 'Procedimiento', key: 'procedure_NUMBER', type: 'text' },
      { header: 'Institución', key: 'institucion', type: 'text' },
      { header: 'Tipo', key: 'contest_TYPE', type: 'text' },
      { header: 'Origen', key: 'publication', type: 'text' },
      { header: 'Presupuesto', key: 'budget', type: 'money' },
      { header: 'Ganador', key: 'ganador', type: 'text' },
      { header: 'Año', key: 'contest_YEAR', type: 'int' },
      { header: 'Fecha de Adjudicación', key: 'award_DATE', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listContestsByState, title, 'Concursos por Estado', 'concursos_por_estado', 'ganador');
  }

  // ==================== ESTADÍSTICAS MENSUALES DE CONCURSOS ====================
  onSubmitContestMonthlyStats(): void {
    if (!this.validate(this.reportContestMonthlyStats)) { return; }
    const v = this.reportContestMonthlyStats.value;
    forkJoin({
      stats: this.reportsService.getContestMonthlyStats(v.year),
      contests: this.contestService.getAllContests().pipe(catchError(() => of([])))
    }).subscribe(({ stats, contests }) => {
      this.listContestMonthlyStats = this.withCarvajalWins(stats, contests, Number(v.year));
      this.setChart('contestMonthlyStats', this.listContestMonthlyStats, 'nombre_MES', 'Mes', 'Estadísticas Mensuales de Concursos', 'unidades');
    });
  }

  onClearContestMonthlyStats(): void {
    this.reportContestMonthlyStats.reset();
    this.listContestMonthlyStats = [];
    this.clearChart('contestMonthlyStats');
  }

  exportContestMonthlyStats(format: string): void {
    if (!this.listContestMonthlyStats || this.listContestMonthlyStats.length === 0) { return; }
    const v = this.reportContestMonthlyStats.value;
    const title = `Estadísticas Mensuales de Concursos ${v.year}`;
    const defs: ColDef[] = [
      { header: 'Mes', key: 'nombre_MES', type: 'text' },
      { header: 'Unidades', key: 'unidades', type: 'unit' },
      { header: 'Total Presupuesto', key: 'total_PRESUPUESTO', type: 'money' },
      { header: 'Adjudicado', key: 'total_ADJUDICADO', type: 'money' },
      { header: 'Sin Adjudicar', key: 'total_SIN_ADJUDICAR', type: 'money' },
      { header: 'Ganados', key: 'ganados', type: 'unit' }
    ];
    this.exportReportRows(format, defs, this.listContestMonthlyStats, title, 'Estadísticas Mensuales de Concursos', 'estadisticas_mensuales_concursos', 'nombre_MES');
  }

  // ==================== DETALLE MENSUAL DE CONCURSOS ====================
  onSubmitContestMonthlyDetail(): void {
    if (!this.validate(this.reportContestMonthlyDetail)) { return; }
    const v = this.reportContestMonthlyDetail.value;
    this.reportsService.getContestMonthlyDetail(v.start_date, v.end_date).subscribe(list => {
      this.listContestMonthlyDetail = list;
      this.setChart('contestMonthlyDetail', this.listContestMonthlyDetail, 'ganador', 'Ganador', 'Detalle Mensual de Concursos');
    });
  }

  onClearContestMonthlyDetail(): void {
    this.reportContestMonthlyDetail.reset();
    this.listContestMonthlyDetail = [];
    this.clearChart('contestMonthlyDetail');
  }

  exportContestMonthlyDetail(format: string): void {
    if (!this.listContestMonthlyDetail || this.listContestMonthlyDetail.length === 0) { return; }
    const v = this.reportContestMonthlyDetail.value;
    const title = `Concursos por Rango de Fechas ${this.formatDate(v.start_date)} al ${this.formatDate(v.end_date)}`;
    const defs: ColDef[] = [
      { header: 'Id Concurso', key: 'id_CONTEST', type: 'int' },
      { header: 'Procedimiento', key: 'procedure_NUMBER', type: 'text' },
      { header: 'Institución', key: 'institucion', type: 'text' },
      { header: 'Tipo', key: 'contest_TYPE', type: 'text' },
      { header: 'Presupuesto', key: 'budget', type: 'money' },
      { header: 'Ganador', key: 'ganador', type: 'text' },
      { header: 'Fecha de Adjudicación', key: 'award_DATE', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listContestMonthlyDetail, title, 'Detalle Mensual de Concursos', 'detalle_mensual_concursos', 'ganador');
  }

  // ==================== ESTADÍSTICAS DE OFERTAS POR SECTOR ====================
  onSubmitOfferStatsBySector(): void {
    if (!this.validate(this.reportOfferStatsBySector)) { return; }
    const v = this.reportOfferStatsBySector.value;
    this.reportsService.getOfferStatsBySector(v.start_date, v.end_date).subscribe(list => {
      this.listOfferStatsBySector = list;
      this.setChart('offerStatsBySector', this.listOfferStatsBySector, 'sector', 'Sector', 'Estadísticas por Sector (Ofertas)', 'unidades');
    });
  }

  onClearOfferStatsBySector(): void {
    this.reportOfferStatsBySector.reset();
    this.listOfferStatsBySector = [];
    this.clearChart('offerStatsBySector');
  }

  exportOfferStatsBySector(format: string): void {
    if (!this.listOfferStatsBySector || this.listOfferStatsBySector.length === 0) { return; }
    const v = this.reportOfferStatsBySector.value;
    const title = `Estadísticas por Sector (Ofertas) ${this.formatDate(v.start_date)} al ${this.formatDate(v.end_date)}`;
    const defs: ColDef[] = [
      { header: 'Sector', key: 'sector', type: 'text' },
      { header: 'Unidades', key: 'unidades', type: 'unit' },
      { header: 'Total Honorarios', key: 'total_HONORARIOS', type: 'money' }
    ];
    this.exportReportRows(format, defs, this.listOfferStatsBySector, title, 'Estadísticas por Sector (Ofertas)', 'estadisticas_por_sector_ofertas', 'sector');
  }

  // ==================== ESTADÍSTICAS DE CONCURSOS POR SECTOR ====================
  onSubmitContestStatsBySector(): void {
    if (!this.validate(this.reportContestStatsBySector)) { return; }
    const v = this.reportContestStatsBySector.value;
    this.reportsService.getContestStatsBySector(v.start_date, v.end_date).subscribe(list => {
      this.listContestStatsBySector = list;
      this.setChart('contestStatsBySector', this.listContestStatsBySector, 'sector', 'Sector', 'Estadísticas por Sector (Concursos)', 'unidades');
    });
  }

  onClearContestStatsBySector(): void {
    this.reportContestStatsBySector.reset();
    this.listContestStatsBySector = [];
    this.clearChart('contestStatsBySector');
  }

  exportContestStatsBySector(format: string): void {
    if (!this.listContestStatsBySector || this.listContestStatsBySector.length === 0) { return; }
    const v = this.reportContestStatsBySector.value;
    const title = `Estadísticas por Sector (Concursos) ${this.formatDate(v.start_date)} al ${this.formatDate(v.end_date)}`;
    const defs: ColDef[] = [
      { header: 'Sector', key: 'sector', type: 'text' },
      { header: 'Unidades', key: 'unidades', type: 'unit' },
      { header: 'Total Presupuesto', key: 'total_PRESUPUESTO', type: 'money' }
    ];
    this.exportReportRows(format, defs, this.listContestStatsBySector, title, 'Estadísticas por Sector (Concursos)', 'estadisticas_por_sector_concursos', 'sector');
  }

  private formatDate(value: any): string {
    if (!value) { return ''; }
    // Las fechas "YYYY-MM-DD" se devuelven tal cual para evitar corrimientos por zona horaria.
    if (typeof value === 'string') {
      const m = value.match(/^(\d{4})-(\d{2})-(\d{2})/);
      if (m) { return `${m[1]}-${m[2]}-${m[3]}`; }
    }
    const dt = new Date(value);
    if (isNaN(dt.getTime())) { return String(value); }
    const y = dt.getFullYear();
    const m = String(dt.getMonth() + 1).padStart(2, '0');
    const d = String(dt.getDate()).padStart(2, '0');
    return `${y}-${m}-${d}`;
  }

  private validate(form: FormGroup): boolean {
    form.markAllAsTouched();
    return form.valid;
  }

  // ==================== EXPORTACIÓN GENÉRICA ====================
  private exportReportRows(format: string, defs: ColDef[], source: any[], title: string, subtitle: string, fileName: string, chartLabelKey?: string): void {
    const moneyHeaders = defs.filter(d => d.type === 'money').map(d => d.header);
    const totals = this.computeTotals(defs, source);
    const percentRows = this.buildPercentRows(defs, source, chartLabelKey);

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
      this.appendTotalsRow(pdfRows, defs, totals, this.formatMoney);
      const series = this.buildChartSeries(defs, source, chartLabelKey);
      const chartImage = this.buildPieChart(series.defs, series.data, title);
      this.exportPdfHojas(pdfRows, title, subtitle, chartImage, totals, defs, source.length, percentRows);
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
      this.appendTotalsRow(excelRows, defs, totals, (v: any) => v);
      this.exportExcel(excelRows, moneyHeaders, fileName, title, percentRows);
    }
  }

  private computeTotals(defs: ColDef[], source: any[]): any {
    const totals: any = {};
    defs.forEach((d: ColDef) => {
      if (d.type === 'money' || d.type === 'unit') {
        totals[d.header] = source.reduce((acc, item) => {
          const v = Number(item[d.key]);
          return acc + (isNaN(v) ? 0 : v);
        }, 0);
      }
    });
    return totals;
  }

  private appendTotalsRow(rows: any[], defs: ColDef[], totals: any, formatMoneyFn: (v: any) => any): void {
    if (rows.length === 0) { return; }
    const totalRow: any = {};
    defs.forEach((d: ColDef) => {
      totalRow[d.header] = '';
    });
    totalRow[defs[0].header] = 'TOTAL';
    let hasUnit = false;
    defs.forEach((d: ColDef) => {
      if (d.type === 'money') {
        totalRow[d.header] = formatMoneyFn(totals[d.header]);
      } else if (d.type === 'unit') {
        hasUnit = true;
        totalRow[d.header] = totals[d.header];
      }
    });
    if (!hasUnit && defs.length > 1 && defs[1].type !== 'money') {
      totalRow[defs[1].header] = rows.length;
    }
    rows.push(totalRow);
  }

  private buildPieChart(defs: ColDef[], source: any[], title: string): string | null {
    if (typeof document === 'undefined' || source.length === 0) { return null; }
    const valueDef = defs.find(d => d.type === 'money')
      || defs.find(d => d.type === 'unit')
      || defs.find(d => d.type === 'int');
    if (!valueDef) { return null; }
    const labelDef = defs.find(d => d.type === 'text') || defs[0];

    const raw = source
      .map(item => {
        const rawLabel = item[labelDef.key];
        let label = (rawLabel === null || rawLabel === undefined) ? '' : String(rawLabel).trim();
        if (label === '') { label = 'Sin dato'; }
        if (label.length > 34) { label = label.slice(0, 33) + '…'; }
        return { label, value: Number(item[valueDef.key]) || 0 };
      })
      .filter(s => s.value !== 0);
    if (raw.length === 0) { return null; }

    const MAX = 10;
    let series = raw;
    if (raw.length > MAX) {
      const top = raw.slice(0, MAX - 1);
      const rest = raw.slice(MAX - 1).reduce((acc, s) => acc + s.value, 0);
      series = [...top, { label: 'Otros', value: rest }];
    }
    const total = series.reduce((acc, s) => acc + s.value, 0);
    if (total <= 0) { return null; }

    const colors = ['#1677ff', '#52c41a', '#faad14', '#f5222d', '#722ed1', '#13c2c2', '#eb2f96', '#fa8c16', '#2f54eb', '#a0d911', '#8c8c8c', '#595959'];
    const fmt = (v: number) => valueDef.type === 'money' ? this.formatMoney(v) : String(Math.round(v));

    const W = 1000, H = 430;
    const canvas = document.createElement('canvas');
    canvas.width = W;
    canvas.height = H;
    const ctx = canvas.getContext('2d');
    if (!ctx) { return null; }

    ctx.fillStyle = '#ffffff';
    ctx.fillRect(0, 0, W, H);

    ctx.fillStyle = '#262626';
    ctx.font = 'bold 20px Arial';
    ctx.textAlign = 'center';
    ctx.fillText(`Gráfico: ${title}`, W / 2, 30);

    const cx = 300, cy = 240, r = 150;
    let start = -Math.PI / 2;
    series.forEach((s, i) => {
      const angle = (s.value / total) * Math.PI * 2;
      const end = start + angle;
      ctx.beginPath();
      ctx.moveTo(cx, cy);
      ctx.arc(cx, cy, r, start, end);
      ctx.closePath();
      ctx.fillStyle = colors[i % colors.length];
      ctx.fill();
      ctx.strokeStyle = '#ffffff';
      ctx.lineWidth = 2;
      ctx.stroke();

      const pct = (s.value / total) * 100;
      if (angle > 0.22) {
        const mid = start + angle / 2;
        const tx = cx + Math.cos(mid) * r * 0.62;
        const ty = cy + Math.sin(mid) * r * 0.62;
        ctx.fillStyle = '#ffffff';
        ctx.font = 'bold 13px Arial';
        ctx.textAlign = 'center';
        ctx.textBaseline = 'middle';
        ctx.fillText(`${pct.toFixed(1)}%`, tx, ty);
      }
      start = end;
    });

    const lx = 560, ly = 90, rowH = 30;
    ctx.textBaseline = 'middle';
    series.forEach((s, i) => {
      const y = ly + i * rowH;
      ctx.fillStyle = colors[i % colors.length];
      ctx.fillRect(lx, y - 9, 18, 18);
      const pct = (s.value / total * 100).toFixed(1);
      ctx.fillStyle = '#262626';
      ctx.font = '13px Arial';
      ctx.textAlign = 'left';
      ctx.fillText(s.label, lx + 28, y);
      ctx.textAlign = 'right';
      ctx.font = 'bold 13px Arial';
      ctx.fillStyle = '#595959';
      ctx.fillText(`${fmt(s.value)} (${pct}%)`, W - 30, y);
    });

    return canvas.toDataURL('image/png');
  }

  /**
   * Gráfico de barras horizontal para comparar montos entre concursantes.
   * Resalta la barra del ganador (Carvajal) y muestra monto y porcentaje del total.
   */
  private buildBarChart(
    rows: Array<{ label: string; value: number; highlight?: boolean }>,
    title: string
  ): string | null {
    if (typeof document === 'undefined' || rows.length === 0) { return null; }
    const W = 1000, H = 440;
    const canvas = document.createElement('canvas');
    canvas.width = W;
    canvas.height = H;
    const ctx = canvas.getContext('2d');
    if (!ctx) { return null; }

    ctx.fillStyle = '#ffffff';
    ctx.fillRect(0, 0, W, H);

    ctx.fillStyle = '#262626';
    ctx.font = 'bold 20px Arial';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'alphabetic';
    ctx.fillText(`Gráfico: ${title}`, W / 2, 32);

    const total = rows.reduce((acc, row) => acc + row.value, 0) || 1;
    const max = Math.max(...rows.map(row => row.value)) || 1;
    const left = 250;
    const right = 190;
    const top = 70;
    const bottom = 20;
    const chartW = W - left - right;
    const chartH = H - top - bottom;
    const rowH = chartH / rows.length;
    const barH = Math.min(26, rowH * 0.62);

    rows.forEach((row, i) => {
      const y = top + i * rowH + rowH / 2;
      const barW = Math.max(2, (row.value / max) * chartW);
      ctx.fillStyle = row.highlight ? '#52c41a' : '#1677ff';
      ctx.fillRect(left, y - barH / 2, barW, barH);

      const label = row.label.length > 26 ? row.label.slice(0, 25) + '…' : row.label;
      ctx.fillStyle = '#262626';
      ctx.font = '13px Arial';
      ctx.textAlign = 'right';
      ctx.textBaseline = 'middle';
      ctx.fillText(label, left - 10, y);

      const pct = (row.value / total) * 100;
      ctx.fillStyle = row.highlight ? '#389e0d' : '#595959';
      ctx.font = 'bold 12px Arial';
      ctx.textAlign = 'left';
      ctx.fillText(`${this.formatMoney(row.value)} (${pct.toFixed(1)}%)`, left + barW + 8, y);
    });

    return canvas.toDataURL('image/png');
  }

  private formatMoney(v: any): string {
    if (v === null || v === undefined) return '';
    const n = Number(v);
    if (isNaN(n)) return String(v);
    return n.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  }

  private exportExcel(
    list: any[],
    moneyHeaders: string[],
    fileName: string,
    title: string,
    percentRows: PercentRow[] = []
  ): void {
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

    // Hoja con la distribución porcentual del reporte (en todos los reportes).
    if (percentRows.length > 0) {
      const pctData = percentRows.map(row => ({
        'Grupo': row.grupo,
        'Cantidad': row.cantidad,
        'Valor': row.valor,
        'Porcentaje (%)': Number(row.porcentaje.toFixed(2))
      }));
      const pctWs = XLSX.utils.json_to_sheet(pctData);
      pctWs['!cols'] = [{ wch: 42 }, { wch: 12 }, { wch: 18 }, { wch: 16 }];
      XLSX.utils.book_append_sheet(wb, pctWs, 'Resumen %');
    }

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

  private exportPdfHojas(
    list: any[],
    title: string,
    subtitle: string,
    chartImage: string | null = null,
    totals?: any,
    defs?: ColDef[],
    count?: number,
    percentRows: PercentRow[] = []
  ): void {
    const keys = list.length ? Object.keys(list[0]) : [];
    const widths = this.autoWidths(list, keys);
    const leftPad = 10;
    const content: any[] = [
      { image: headerImageBase64, width: 600, alignment: 'center' },
      { text: title, style: 'title', alignment: 'center', margin: [0, 10, 0, 5] },
      { text: subtitle, alignment: 'center', margin: [0, 0, 0, 15] }
    ];
    if (chartImage) {
      content.push({ image: chartImage, width: 620, alignment: 'center', margin: [0, 0, 0, 15] });
    }
    if (defs && totals && count !== undefined) {
      const summaryLines: any[] = [];
      summaryLines.push({ text: `Cantidad de registros: ${count}`, bold: true, margin: [10, 0, 0, 4] });
      defs.forEach((d: ColDef) => {
        if (d.type === 'money' && totals[d.header] !== undefined && totals[d.header] !== null) {
          summaryLines.push({ text: `Total ${d.header}: ${this.formatMoney(totals[d.header])}`, margin: [10, 0, 0, 2] });
        } else if (d.type === 'unit' && totals[d.header] !== undefined && totals[d.header] !== null) {
          summaryLines.push({ text: `Total ${d.header}: ${totals[d.header]}`, margin: [10, 0, 0, 2] });
        }
      });
      if (summaryLines.length > 0) {
        content.push(...summaryLines, { text: '', margin: [0, 0, 0, 10] });
      }
    }
    if (percentRows.length > 0) {
      content.push(
        { text: 'Distribución porcentual del reporte', style: 'subtitle', margin: [leftPad, 0, 0, 6] },
        {
          table: {
            headerRows: 1,
            widths: ['*', 70, 140, 90],
            body: [
              ['Grupo', 'Cantidad', 'Valor', 'Porcentaje'],
              ...percentRows.map(row => [this.wrapLong(row.grupo), row.cantidadTexto, row.valorTexto, row.porcentajeTexto])
            ]
          },
          margin: [leftPad, 0, leftPad, 14],
          layout: 'lightHorizontalLines'
        }
      );
    }
    content.push(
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
    );
    const docDefinition: any = {
      pageSize: 'LETTER',
      pageOrientation: 'landscape',
      pageMargins: [30, 30, 30, 30],
      defaultStyle: { fontSize: 8 },
      content,
      styles: {
        title: { fontSize: 16, bold: true },
        subtitle: { fontSize: 11, bold: true },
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

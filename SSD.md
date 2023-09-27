# SSD notes

I have currently several SSD drives and I'm curious how long they will last.

Most important parameter from datasheets is called TBW, which is `Total Bytes
Written` threshold.  Reading  "Limited Warranty" documents included with drives
it seems that warranty  is void when this TBW threshold exceeding.


# Kingston SA400

I have 2 different Kingston drives - both are SA400 models.
Datasheet can be found here: https://www.kingston.com/datasheets/SA400S37_us.pdf

For my 240GB drive there is TBW = 80 TB
For my 480GB drive there is TBW = 160 TB

Other interesting details:
- up to 300MB/s write for 240GB drive
- up to 450MB/s write for 480GB drive

Of course those write speeds are under specific ideal conditions.

Kingston is not disclosing details on used technology or cache.

# Samsung QVO 870

I have one Samsun QVO 870, 1TB drive.

According to datasheet: https://download.semiconductor.samsung.com/resources/data-sheet/Samsung_SSD_870_QVO_Data_Sheet_Rev1.1_10129514072903.pdf

For my 1TB drive there is TBW = 360TB

Other interesting details from datasheet:
- 1GB LPDDR4 DRAM Cache
- up to 560MB/s writes (when optimized)
- technology 4bit MLC V-NAND

